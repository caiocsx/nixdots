"""Serve BlueZ Agent1 while Quickshell owns the other end of the pipes."""

import asyncio
import json
import re
import sys

from dbus_next import BusType, Message, MessageType
from dbus_next.aio import MessageBus

PATH = "/org/quickshell/BluetoothAgent"
AGENT = "org.bluez.Agent1"
MANAGER = "org.bluez.AgentManager1"
DBUS = "org.freedesktop.DBus"
SIGNATURES = {
    "Release": "",
    "Cancel": "",
    "RequestPinCode": "o",
    "RequestPasskey": "o",
    "RequestConfirmation": "ou",
    "DisplayPinCode": "os",
    "DisplayPasskey": "ouq",
    "RequestAuthorization": "o",
    "AuthorizeService": "os",
}


def emit(**event):
    print(json.dumps(event), flush=True)


def error(call, name):
    return Message.new_error(call, "org.bluez.Error." + name, name)


class Agent:
    def __init__(self, bus, owner):
        self.bus = bus
        self.owner = owner
        self.stopped = asyncio.Event()
        self.serial = 0
        self.pending = None
        self.timer = None

    def close(self):
        if self.timer:
            self.timer.cancel()
            self.timer = None
            emit(event="close")
        self.pending = None

    def cancel(self):
        if self.pending:
            self.bus.send(error(self.pending, "Canceled"))
        self.close()

    def handle(self, call):
        if (
            call.sender == DBUS
            and call.message_type == MessageType.SIGNAL
            and call.interface == DBUS
            and call.member == "NameOwnerChanged"
            and call.body[:2] == ["org.bluez", self.owner]
        ):
            self.stopped.set()
            return

        if call.message_type != MessageType.METHOD_CALL or call.path != PATH or call.interface != AGENT:
            return
        if call.sender != self.owner:
            return error(call, "Rejected")
        kind = call.member
        if SIGNATURES.get(kind) != call.signature:
            return error(call, "Rejected")
        if kind in ("Cancel", "Release"):
            self.cancel()
            if kind == "Release":
                self.stopped.set()
            return Message.new_method_return(call)
        if self.pending:
            return error(call, "Rejected")

        display = kind.startswith("Display")
        self.serial += 1
        if self.timer:
            self.timer.cancel()
        self.timer = asyncio.get_running_loop().call_later(60, self.cancel)
        if not display:
            self.pending = call
        code = ""
        if kind in ("RequestConfirmation", "DisplayPasskey"):
            code = f"{call.body[1]:06d}"
        elif kind == "DisplayPinCode":
            code = call.body[1]
        emit(event="prompt", id=self.serial, kind=kind, device=call.body[0],
             code=code, entered=call.body[2] if kind == "DisplayPasskey" else 0,
             service=call.body[1] if kind == "AuthorizeService" else "")
        # Display methods return immediately. Keep the code visible until Cancel.
        return Message.new_method_return(call) if display else True

    def answer(self, reply):
        if reply.get("id") != self.serial or not self.timer:
            return
        call = self.pending
        if call:
            value = reply.get("value", "")
            result = error(call, "Rejected")
            if reply.get("accept") is True and isinstance(value, str):
                if call.member == "RequestPasskey":
                    if re.fullmatch(r"[0-9]{1,6}", value):
                        result = Message.new_method_return(call, "u", [int(value)])
                elif call.member == "RequestPinCode":
                    if re.fullmatch(r"[A-Za-z0-9]{1,16}", value):
                        result = Message.new_method_return(call, "s", [value])
                else:
                    result = Message.new_method_return(call)
            self.bus.send(result)
        self.close()

    async def read_replies(self):
        reader = asyncio.StreamReader()
        await asyncio.get_running_loop().connect_read_pipe(
            lambda: asyncio.StreamReaderProtocol(reader), sys.stdin
        )
        while line := await reader.readline():
            try:
                reply = json.loads(line)
            except ValueError:
                continue
            if isinstance(reply, dict):
                self.answer(reply)


async def run():
    bus = await MessageBus(bus_type=BusType.SYSTEM).connect()

    async def invoke(destination, path, interface, member, signature, body):
        call = Message(destination=destination, path=path, interface=interface,
                       member=member, signature=signature, body=body)
        reply = await asyncio.wait_for(bus.call(call), 10)
        if reply.message_type == MessageType.ERROR:
            raise RuntimeError(reply.error_name)
        return reply.body

    try:
        # Watch first so a bluetoothd restart never leaves a stale registration.
        rule = "type='signal',sender='org.freedesktop.DBus',interface='org.freedesktop.DBus',member='NameOwnerChanged',arg0='org.bluez'"
        await invoke(DBUS, "/org/freedesktop/DBus", DBUS, "AddMatch", "s", [rule])
        owner, = await invoke(DBUS, "/org/freedesktop/DBus", DBUS, "GetNameOwner", "s", ["org.bluez"])
        agent = Agent(bus, owner)
        bus.add_message_handler(agent.handle)
        await invoke(owner, "/org/bluez", MANAGER, "RegisterAgent", "os", [PATH, "KeyboardDisplay"])
        await invoke(owner, "/org/bluez", MANAGER, "RequestDefaultAgent", "o", [PATH])
        emit(event="ready")
        tasks = [asyncio.create_task(coro) for coro in (
            agent.read_replies(), agent.stopped.wait(), bus.wait_for_disconnect()
        )]
        await asyncio.wait(tasks, return_when=asyncio.FIRST_COMPLETED)
    finally:
        # BlueZ unregisters all agents owned by this unique bus connection.
        bus.disconnect()


if __name__ == "__main__":
    try:
        asyncio.run(run())
    except (OSError, RuntimeError, EOFError) as exc:
        print(f"Bluetooth agent unavailable: {exc}", file=sys.stderr)
        sys.exit(1)
