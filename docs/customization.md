# Customization

## Adapt the configuration

This repository reflects my hardware, identity, and workflow. Use individual modules as a reference or adapt the full configuration before the first installation or migration. Applying it unchanged also applies my personal settings.

| Setting | Where to edit | What to check |
| --- | --- | --- |
| Hardware and storage | `hosts/<host>/hardware-configuration.nix` | Generate this on your machine; never reuse the committed disk UUIDs. |
| Host and GPU | `hosts/<host>/configuration.nix` | Hostname, hardware module import, system keyboard, gaming and Ollama imports. |
| Monitors and input | `hosts/<host>/home.nix` | Output name, resolution, refresh rate, scale, Hyprland keyboard, touchpad settings. |
| Boot | `modules/nixos/core/boot.nix` | GRUB, UEFI, `/boot`, and any settings needed for your storage setup. |
| User account | `flake.nix` | Set `user.name` and review `user.home` for both hosts. |
| Account settings | `modules/nixos/core/users.nix` | Review groups and any required UID. |
| Home Manager state version | `modules/home/default.nix` | Preserve the existing `home.stateVersion` on a migrated system. |
| Locale and time | `modules/nixos/core/system-defaults.nix` | Defaults are `en_US.UTF-8` and `America/Recife`. |
| Git identity | `modules/home/programs/cli/git.nix` | Replace the author name and email. |
| Applications and services | `modules/home/programs/`, `modules/nixos/services/` | Review installed apps, enabled services, and their preferences; remove imports you do not need. |
| Session commands | `modules/home/session.nix` | Set `BROWSER`, `EDITOR`, and `TERMINAL`. |
| Shortcuts and default apps | `modules/home/desktop/hyprland/config/binds.nix`, `modules/home/xdg/` | Adapt keybindings, application commands, and file associations to your workflow. |
| System state version | `hosts/<host>/configuration.nix` | Preserve the existing value on a migrated system. |

### Configure the user account

Both hosts share the `user` definition in [`flake.nix`](../flake.nix). Set `user.name` once. The home directory defaults to `/home/${name}`. NixOS and Home Manager use these values for the account, group memberships, Snapper permissions, and host-specific imports.

On an existing installation, plan the migration of files and ownership separately. Git author settings are independent of the login name.

### Check hardware-specific assumptions

Atlas imports the NVIDIA module and sets NVIDIA environment variables in its `home.nix`. Hyperion imports the AMD module and configures the laptop display and touchpad. Remove or adapt those settings when changing GPUs; copying just the generated hardware file is not enough.

When running Hyprland, `hyprctl monitors` lists detected output names and modes. Set the matching values in the host's `home.nix`. Configure the system keyboard in `configuration.nix` and the compositor keyboard in `home.nix`.

### Keep state versions stable

`system.stateVersion` and `home.stateVersion` select compatibility defaults; they do not select package versions. Keep the previous values when migrating an existing installation. Package revisions come from `flake.lock`. See the [NixOS configuration documentation](https://wiki.nixos.org/wiki/NixOS_system_configuration) for background.

## Add a host

Use an existing host as a starting point. For example, from the repository root:

```bash
cp -r hosts/hyperion hosts/myhost
```

Replace `hosts/myhost/hardware-configuration.nix` with the file generated for the target machine using the appropriate [installation workflow](installation.md). Do this before building: the copied hardware file still refers to Hyperion's disks.

Edit `configuration.nix` and `home.nix` for your hardware, then add an entry next to `atlas` and `hyperion` inside `nixosConfigurations` in [`flake.nix`](../flake.nix):

```nix
myhost = nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";
  specialArgs = { inherit inputs user; };
  modules = commonModules ++ [ ./hosts/myhost/configuration.nix ];
};
```

Set `networking.hostName = "myhost";` in the new host configuration. Matching the hostname and flake output lets the default `nh` workflow select the right host.

```bash
git add flake.nix hosts/myhost
nix flake check --no-build
sudo nixos-rebuild build --flake .#myhost
```

`flake.nix` is maintained by hand. New modules are loaded only when referenced by an `imports` list, and new files must be added to Git for Git-backed flakes to include them. See the [NixOS flakes guide](https://wiki.nixos.org/wiki/Flakes).

## Change the desktop

| Change | File or directory |
| --- | --- |
| Palette, fonts, icons, cursor | [`modules/nixos/theme/stylix.nix`](../modules/nixos/theme/stylix.nix) |
| Shared colors, spacing, opacity, blur | [`modules/home/theme/tokens.nix`](../modules/home/theme/tokens.nix) |
| Hyprland behavior and rules | [`modules/home/desktop/hyprland/config/`](../modules/home/desktop/hyprland/config/) |
| Shortcuts and application commands | [`binds.nix`](../modules/home/desktop/hyprland/config/binds.nix) |
| Vicinae settings and extensions | [`vicinae.nix`](../modules/home/desktop/vicinae.nix) |
| Panel modules and styling | [`waybar.nix`](../modules/home/desktop/waybar.nix) |
| Screenshots | [`screenshot.nix`](../modules/home/desktop/scripts/screenshot.nix) |
| Lock screen and idle behavior | [`hyprlock.nix`](../modules/home/desktop/hyprlock.nix), [`hypridle.nix`](../modules/home/desktop/hypridle.nix) |
| Default applications and launcher entries | [`modules/home/xdg/`](../modules/home/xdg/) |
| Thunar archive integration | [`thunar.nix`](../modules/nixos/programs/thunar.nix) |

Stylix supplies the base palette and fonts; the custom desktop components consume the shared theme tokens. To choose another theme, change `stylix.base16Scheme` in `modules/nixos/theme/stylix.nix` to your preferred Base16 scheme and review `stylix.polarity` for a light or dark appearance. Fonts, icons, and cursor settings live in the same file. Use `modules/home/theme/tokens.nix` for shared component styling such as spacing, opacity, and blur.

Hyprland reads `BROWSER`, `EDITOR`, and `TERMINAL` from [`session.nix`](../modules/home/session.nix). The `apps` set in `binds.nix` sets the file manager (`thunar`) and system monitor (`btop`) directly. When switching applications, review the installed packages, [MIME associations](../modules/home/xdg/mime-apps.nix), and [desktop entries](../modules/home/xdg/desktop-entries.nix) separately. MIME associations use desktop file IDs such as `zen-beta.desktop` and stay unchanged when you edit a session command.

Shortcut descriptions are declared alongside their binds and can be searched with `SUPER + Alt + K`. Launcher settings and extensions are in `vicinae.nix`; the Hyprland workspace rules match application window classes in `rules.nix`.

## Add packages or modules

Use `modules/home/programs/cli/packages.nix` or `gui/packages.nix` for shared user packages. A package specific to one machine belongs in that host's `home.nix`.

For an application with configuration, create a module next to similar programs and add it to the directory's `default.nix` imports. System services belong under `modules/nixos/`; user programs and desktop preferences belong under `modules/home/`.

New flake inputs go in `flake.nix`. The existing `specialArgs` and `extraSpecialArgs` wiring makes `inputs` and `user` available to NixOS and Home Manager modules.

After editing, [validate and rebuild](usage.md#apply-changes).
