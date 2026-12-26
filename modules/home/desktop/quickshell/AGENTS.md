# Quickshell

## Ownership

- Keep `config/shell.qml` focused on composition. Use `Variants` over
  `Quickshell.screens` for one `Bar` per screen. Pass the bar's `ShellScreen`
  to monitor-specific widgets. Anchor the left, center and right sections
  independently so changes in side widths leave the clock centered.
- Keep reusable controls in `config/components/`. Pass data through properties
  and report user actions through signals. Reuse `StyledText`, `Icon`,
  `IconButton`, `ListRow`, `Slider` and `Toggle` where they fit.
- Put shared system integrations in `config/services/`. Expose reactive state
  and small operations that tolerate missing devices. Keep PipeWire tracking
  and device selection in `Audio.Channel`, shared by input and output.
- Under `config/modules/bar/`, widgets display status and handle quick actions.
  Wire menu triggers in `Bar.qml` with `BarState.popup.toggle(trigger, menu)`.
  Pass a `Component` so the popup can load it on demand. Follow `AudioMenu.qml`
  for composing controls with typed inputs such as `Services.Audio.Channel`.
- Keep shared visibility, the single `bar` IPC target and one `BarPopup` in
  `BarState.qml`. Register IPC once across monitors. Let `BarPopup.qml` handle
  menu width, screen selection, placement, focus, dismissal and unloading.
  Let each menu derive its height from its content.
  Close the popup when the bar hides or the trigger disappears.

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
- Use typed required inputs, lists and function signatures. Forward properties
  with aliases. Keep derived state in `readonly` bindings. Update the source
  property in handlers to preserve those bindings.
- For delegates that reference outer IDs, use `pragma ComponentBehavior: Bound`
  and declare the model data they consume as typed required properties.
  See `Workspaces.qml` and `AudioControl.qml`.

## Theme and icons

- Nix generates `core/theme.js`. Edit the shared theme or the generator in
  `default.nix`. Keep the `Tokens` import inside `config/core/Theme.qml`.
- Use semantic colors such as `Theme.border`, `Theme.highlight` and `Theme.selected`,
  plus `Theme.mix` and `Theme.withAlpha`. Use `Theme.font`, `Theme.spacing` and
  `Theme.animation` for shared styling. Keep control geometry local.
- Keep Nerd Font glyphs and pure selection helpers in `config/core/Icons.qml`.
  Reuse `Icons.volumeIcon(volume, muted)` across the bar and menu.

## Verification

From the repository root, build the Home Manager config before testing.
When adding files, check that the output includes them, especially under
`core/`. Update `default.nix` if needed.

```sh
cfg=$(nix build --no-link --print-out-paths .#nixosConfigurations.atlas.config.home-manager.users.caiocsx.programs.quickshell.configs.default) &&
  qs -p "$cfg"
```

- A successful build only verifies packaging. Under Hyprland, check runtime
  logs and open affected menus to exercise deferred QML.
- For bar changes, check placement on available monitors, switching triggers,
  Escape, outside clicks, focus release and reopening after dismissal.
- In another terminal, find the test PID with `qs list`. With a menu open,
  run `qs ipc --pid "$pid" call bar toggle` using that PID,
  restore visibility with a second call and verify the menu stays closed.
- Use simulated devices for tests that change device state.
