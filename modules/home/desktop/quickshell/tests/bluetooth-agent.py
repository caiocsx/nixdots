"""Run with dbus-run-session and the same Python environment as the agent."""

import asyncio
import json
import os
import runpy
import sys
import unittest
from pathlib import Path
from unittest.mock import Mock, patch

from dbus_next import Message, MessageType
from dbus_next.aio import MessageBus

DEVICE = "/org/bluez/hci0/dev_00_11_22_33_44_55"
SCRIPT = Path(__file__).resolve().parents[1] / "scripts/bluetooth-agent.py"


async def disconnect(bus):
    bus.disconnect()
    await bus.wait_for_disconnect()
    # dbus-next shuts down the socket but leaves its file objects open.
    bus._stream.close()
    bus._sock.close()


class Pairing(unittest.IsolatedAsyncioTestCase):
    async def asyncSetUp(self):
        self.bus = await MessageBus().connect()
        self.addAsyncCleanup(disconnect, self.bus)
        await self.bus.request_name("org.bluez")
        self.bus.add_message_handler(self.manager)
        await self.start_agent()

    async def start_agent(self):
        self.default = False
        self.process = await asyncio.create_subprocess_exec(
            sys.executable, str(SCRIPT),
            env={**os.environ, "DBUS_SYSTEM_BUS_ADDRESS": os.environ["DBUS_SESSION_BUS_ADDRESS"]},
            stdin=asyncio.subprocess.PIPE, stdout=asyncio.subprocess.PIPE,
        )
        self.addAsyncCleanup(self.stop, self.process)
        await self.event("ready")
        self.assertTrue(self.default)

    async def stop(self, process):
        process.stdin.close()
        await asyncio.wait_for(process.wait(), 2)

    def manager(self, call):
        if call.interface != "org.bluez.AgentManager1":
            return
        if call.member == "RegisterAgent":
            self.owner = call.sender
            self.path, capability = call.body
            self.assertEqual(capability, "KeyboardDisplay")
        elif call.member == "RequestDefaultAgent":
            self.default = call.body == [self.path]
        return Message.new_method_return(call)

    async def event(self, name):
        data = json.loads(await asyncio.wait_for(self.process.stdout.readline(), 3))
        self.assertEqual(data["event"], name)
        return data

    def call(self, member, signature="", *body, bus=None):
        message = Message(destination=self.owner, path=self.path, interface="org.bluez.Agent1",
                          member=member, signature=signature, body=list(body))
        return asyncio.create_task(asyncio.wait_for((bus or self.bus).call(message), 3))

    def answer(self, serial, accept=True, value=""):
        data = dict(id=serial, accept=accept, value=value)
        self.process.stdin.write((json.dumps(data) + "\n").encode())

    async def test_interactive(self):
        for method, value, expected in [
            ("RequestPasskey", "000123", [123]),
            ("RequestPinCode", "A123", ["A123"]),
            ("RequestAuthorization", "", []),
        ]:
            reply = self.call(method, "o", DEVICE)
            prompt = await self.event("prompt")
            self.answer(prompt["id"], value=value)
            self.assertEqual((await reply).body, expected)
            await self.event("close")

        reply = self.call("RequestConfirmation", "ou", DEVICE, 42)
        prompt = await self.event("prompt")
        self.assertEqual(prompt["code"], "000042")
        self.answer(prompt["id"], False)
        self.assertEqual((await reply).error_name, "org.bluez.Error.Rejected")
        await self.event("close")

        reply = self.call("AuthorizeService", "os", DEVICE, "test-uuid")
        prompt = await self.event("prompt")
        self.assertEqual(prompt["service"], "test-uuid")
        self.answer(prompt["id"] - 1)
        await self.call("Cancel")
        self.assertEqual((await reply).error_name, "org.bluez.Error.Canceled")
        await self.event("close")

    async def test_display(self):
        await self.call("DisplayPinCode", "os", DEVICE, "0001")
        self.assertEqual((await self.event("prompt"))["code"], "0001")
        for entered in (0, 1, 2):
            await self.call("DisplayPasskey", "ouq", DEVICE, 444, entered)
            self.assertEqual((await self.event("prompt"))["entered"], entered)
        await self.call("Cancel")
        await self.event("close")
        await self.call("Release")
        self.assertEqual(await asyncio.wait_for(self.process.wait(), 3), 0)

    async def test_sender_and_validation(self):
        other = await MessageBus().connect()
        self.addAsyncCleanup(disconnect, other)
        fake = await self.call("RequestAuthorization", "o", DEVICE, bus=other)
        self.assertEqual(fake.error_name, "org.bluez.Error.Rejected")
        pending = self.call("RequestPasskey", "o", DEVICE)
        prompt = await self.event("prompt")
        second = await self.call("RequestPinCode", "o", DEVICE)
        self.assertEqual(second.error_name, "org.bluez.Error.Rejected")
        self.answer(prompt["id"], value="1234567")
        self.assertEqual((await pending).message_type, MessageType.ERROR)

    async def test_cancel_during_input(self):
        pending = self.call("RequestPinCode", "o", DEVICE)
        old = await self.event("prompt")
        await self.call("Cancel")
        self.assertEqual((await pending).error_name, "org.bluez.Error.Canceled")
        await self.event("close")

        pending = self.call("RequestPinCode", "o", DEVICE)
        current = await self.event("prompt")
        self.answer(old["id"], value="stale")
        self.answer(current["id"], value="fresh")
        self.assertEqual((await pending).body, ["fresh"])
        await self.event("close")

    async def test_agent_restart_during_input(self):
        pending = self.call("RequestPasskey", "o", DEVICE)
        await self.event("prompt")
        self.process.kill()
        await asyncio.wait_for(self.process.wait(), 3)
        self.assertEqual((await pending).message_type, MessageType.ERROR)

        await self.start_agent()
        pending = self.call("RequestAuthorization", "o", DEVICE)
        prompt = await self.event("prompt")
        self.answer(prompt["id"])
        self.assertEqual((await pending).message_type, MessageType.METHOD_RETURN)
        await self.event("close")

    async def test_bluez_restarted(self):
        await self.bus.release_name("org.bluez")
        self.assertEqual(await asyncio.wait_for(self.process.wait(), 3), 0)


class Timeout(unittest.IsolatedAsyncioTestCase):
    async def test_expired_request(self):
        module = runpy.run_path(str(SCRIPT))
        bus = Mock()
        agent = module["Agent"](bus, ":1.1")
        call = Message(path=module["PATH"], interface=module["AGENT"],
                       sender=":1.1", serial=1, member="RequestPasskey",
                       signature="o", body=[DEVICE])
        loop = asyncio.get_running_loop()
        with patch.object(loop, "call_later") as schedule, patch("builtins.print"):
            agent.handle(call)
            delay, expire = schedule.call_args.args
            self.assertEqual(delay, 60)
            expire()
            agent.answer({"id": 1, "accept": True, "value": "123456"})

        self.assertIsNone(agent.pending)
        self.assertIsNone(agent.timer)
        bus.send.assert_called_once()
        self.assertEqual(bus.send.call_args.args[0].error_name, "org.bluez.Error.Canceled")


if __name__ == "__main__":
    unittest.main()
