# Quickshell

Use this guide for architecture, QML conventions and verification. For visual
design, interaction and accessibility, see the `quickshell-design` skill.
Paths in the next sections are relative to this module.

## Ownership

- Keep the shell entry point focused on composition. Use `Variants` over
  `Quickshell.screens` for one bar per screen. Pass the corresponding
  `ShellScreen` to widgets that depend on the monitor. Anchor the left,
  center and right sections independently so the clock stays centered.
- Prefer an inline component for a small type repeated within one file.
  Give a complex type or a type shared across files its own file. Keep
  feature-specific components beside their consumers. Put components shared
  by several bar menus in `config/modules/bar/menus/components/` and those
  shared across shell surfaces in `config/components/`.
- Reuse existing controls where they fit. Pass typed inputs through properties
  and report user actions through signals. Keep domain decisions in the
  consuming feature and system operations in services.
- Put shared integrations in `config/services/`. Expose reactive state and
  operations that tolerate missing devices. Share PipeWire tracking and
  device selection between input and output.
- Let widgets display status and handle quick actions. Wire menu triggers
  in the bar with `BarState.popup.toggle(trigger, menu)`. Pass a `Component`
  for on-demand loading. Let each menu derive its height from its content.
- Keep visibility, one popup and the single `bar` IPC target in shared bar
  state across monitors. The popup owns width, screen selection, placement,
  focus, dismissal and unloading. Close it when the bar hides or its trigger
  disappears. Keep standalone prompts in `config/modules/dialogs/` so they
  work independently of bar visibility.
- Tie menu-owned discovery and timers to the loaded menu. Restore prior
  discovery state on dismissal. Services may keep pending operations and
  time-limited feedback alive across menu and dialog transitions.

## QML conventions

- Match PascalCase filenames to component types. Keep `shell.qml` lowercase.
  Use lower camel case for IDs, properties, signals and functions. Prefer
  `root` when the root needs an ID. Name signals for events (`moved`) and
  functions for actions (`setVolume`).
- Put pragmas first, then unversioned imports grouped by Quickshell, Qt and
  local `qs.*` modules. Import only what the file uses. Sibling types are
  available locally. Use `pragma Singleton` for shared singletons.
- Use `QtQml` when only core Qt types are needed, `QtQuick` for visual types
  and colors, `QtQuick.Layouts` for layouts and `QtQuick.Templates as T` for
  custom controls based on templates.
- Import `qs.core` and `qs.components` directly. Use `qs.services as Services`
  to distinguish services from widgets and `Quickshell.Bluetooth as BT` in
  the Bluetooth service.
- Prefer this order where practical — ID, required inputs, other properties
  and aliases, derived state, signals, bindings, handlers, functions, children
  and behaviors. Keep inline types near their uses. Preserve child order
  where it affects layout or stacking.
- Keep imports together and leave one blank line before the root object.
  Leave one blank line after an ID. Keep related declarations, bindings
  and single-line handlers together within their respective groups. Use
  one blank line between logical groups, multiline handlers, functions
  and child objects.
- Use typed required inputs, lists and function signatures. Forward properties
  with aliases. Keep derived state in `readonly` bindings. Update the source
  property in handlers to preserve those bindings.
- For delegates that reference outer IDs, use `pragma ComponentBehavior: Bound`
  and declare the model data they consume as typed required properties.

## Theme and icons

- Nix generates `core/theme.js` in the build output. Edit the shared theme
  or the Nix generator. Keep the `Tokens` import inside the `Theme` singleton.
- Use semantic colors such as `Theme.border`, `Theme.highlight` and `Theme.selected`,
  plus `Theme.mix` and `Theme.withAlpha`. Use `Theme.font`, `Theme.spacing` and
  `Theme.animation` for shared styling. Keep control geometry local.
- Keep Nerd Font glyphs and pure selection helpers in the `Icons` singleton.
  Share the same selection logic between widgets and their menus.

## Verification

From the repository root, build the Home Manager config before testing.
Check that new files are present in the output. The generator lists files
under `config/core/` explicitly. Update that list when adding or moving them.

```sh
cfg=$(nix build --no-link --print-out-paths .#nixosConfigurations.atlas.config.home-manager.users.caiocsx.programs.quickshell.configs.default) &&
  QS_DISABLE_BLUETOOTH_AGENT=1 qs -p "$cfg"
```

- Disable the pairing agent in extra shell instances so they leave the session's
  default BlueZ agent alone. Test Agent1 on a private bus with
  `dbus-run-session -- python3 modules/home/desktop/quickshell/tests/bluetooth-agent.py`
  using Python with `dbus-next`.
- A successful build verifies packaging. Under Hyprland, inspect runtime
  logs and open affected menus to exercise deferred QML. Report which checks
  used simulated devices and which could not run.
- For bar changes, check placement on available monitors, switching triggers,
  Escape, outside clicks, focus release and reopening after dismissal.
- In another terminal, find the test PID with `qs list`. With a menu open,
  run `qs ipc --pid "$pid" call bar toggle` using that PID,
  restore visibility with a second call and verify the menu stays closed.
- Use simulated devices for tests that change device state.
- While editing a Wi-Fi password, add and reorder nearby networks. Check that
  the draft stays with its network and clears on cancellation, removal, switching
  networks or closing the menu. Use a dummy value and log only its length.
- Start pairing one device, then try a second and connect a previously paired
  device. Only the second pairing should be blocked. Simulate failure with the
  menu closed. Reopen during the service’s retention window and verify that the
  message expires after its visible timeout. Cancel a new attempt and verify
  that it produces no failure.
