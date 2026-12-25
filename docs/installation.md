# Installation

## Before you start

This is a personal configuration with many machine- and user-specific settings. It is strongly recommended to fork it, adapt the selected host and user using the [customization checklist](customization.md#adapt-the-configuration), and push your changes before booting the installer. Editing the configuration in the live environment is possible, but means changing several files with the tools available there, such as `nano`. During installation, clone the repository you prepared and generate the hardware configuration for the target machine.

The commands use concrete examples throughout:

| Example | Replace with |
| --- | --- |
| `/dev/nvme0n1` | Your target disk |
| `/dev/nvme0n1p1` | Your EFI partition |
| `/dev/nvme0n1p2` | Your Btrfs partition |
| `/dev/nvme0n1p3` | Your swap partition |
| `atlas` | Your selected flake host, such as `hyperion` |
| `caiocsx` | `user.name` in `flake.nix`, shared by both hosts |
| `/home/caiocsx` | `user.home` in `flake.nix`, derived from `user.name` by default |
| `users` | Your primary user group, if you changed it in the Nix configuration |

Replace these examples directly in commands and configuration files. Keep `flake.lock` unchanged for the first installation.

The supplied hosts target `x86_64-linux` and UEFI with GRUB. This guide follows the [NixOS manual installation workflow](https://nixos.org/manual/nixos/stable/#sec-installation-installing).

## Storage layout

The example uses one Btrfs filesystem with `root`, `home`, and `nix` subvolumes, a FAT32 EFI partition mounted at `/boot`, and a Linux swap partition. Snapper keeps hourly, daily, weekly, and monthly snapshots of `/` and `/home` on that same filesystem. These snapshots help undo local changes but are not a backup against disk failure.

## Install from a live USB

### 1. Boot the live USB and connect

Boot a [NixOS installation image](https://nixos.org/download/) in UEFI mode and connect to the internet using Ethernet, the desktop network settings, or `nmtui`. Open a terminal and enter a root shell for the installation:

```bash
sudo -i
```

### 2. Partition and format

Open the target disk in `cfdisk`. For a new disk, choose a GPT partition table and create these partitions:

```bash
cfdisk /dev/nvme0n1
```

| Partition | Size | Type |
| --- | --- | --- |
| `/dev/nvme0n1p1` | 1 GiB | EFI System |
| `/dev/nvme0n1p2` | Remaining space after reserving swap | Linux filesystem |
| `/dev/nvme0n1p3` | Size according to your available space and expected memory use | Linux swap |

Write the changes and quit `cfdisk`. **Formatting erases the selected partitions.** For dual boot, preserve the existing OS partitions and EFI partition; create Linux and swap partitions in available space.

These commands are for new partitions on a dedicated disk. For dual boot, substitute the actual partition paths and do not run `mkfs.fat` or `mkswap` on an existing EFI or swap partition you intend to reuse; format only the new Linux and swap partitions.

Format the partitions and create Btrfs subvolumes:

```bash
mkfs.fat -F 32 -n boot /dev/nvme0n1p1
mkfs.btrfs -L nixos /dev/nvme0n1p2
mkswap /dev/nvme0n1p3
swapon /dev/nvme0n1p3
mount /dev/nvme0n1p2 /mnt
btrfs subvolume create /mnt/root
btrfs subvolume create /mnt/home
btrfs subvolume create /mnt/nix
btrfs subvolume create /mnt/root/.snapshots
btrfs subvolume create /mnt/home/.snapshots
umount /mnt
```

Formatting erases the selected partition. Encryption requires additional setup.

### 3. Mount the filesystems

```bash
mount -o subvol=root,compress=zstd,noatime /dev/nvme0n1p2 /mnt
mkdir -p /mnt/home /mnt/nix
mount -o subvol=home,compress=zstd,noatime /dev/nvme0n1p2 /mnt/home
mount -o subvol=nix,compress=zstd,noatime /dev/nvme0n1p2 /mnt/nix
mkdir -p /mnt/boot
mount /dev/nvme0n1p1 /mnt/boot
findmnt -R /mnt
```

### 4. Clone and generate hardware settings

Continue in the installer's root shell:

```bash
mkdir -p /mnt/etc
git clone https://github.com/caiocsx/nixdots.git /mnt/etc/nixdots
cd /mnt/etc/nixdots
nixos-generate-config --root /mnt
cp /mnt/etc/nixos/hardware-configuration.nix hosts/atlas/hardware-configuration.nix
git add hosts/atlas/hardware-configuration.nix
```

Use your fork's URL and the same host name in both file paths and the installation command. The `cp` command replaces that host's hardware file. If you created additional files in the live environment, stage those too.

### 5. Install and set passwords

```bash
nixos-install --root /mnt --flake .#atlas --option extra-experimental-features 'nix-command flakes'
nixos-enter --root /mnt -c 'passwd caiocsx'
reboot
```

The installer prompts for the root password; the second command sets your user's password. Remove the installation media when rebooting.

### 6. Move the checkout after login

Log in as your configured user and move the repository into the location expected by the shell aliases and `nh`:

```bash
sudo mv /etc/nixdots /home/caiocsx/nixdots
sudo chown -R caiocsx:users /home/caiocsx/nixdots
cd /home/caiocsx/nixdots
```

Keep the checkout at `~/nixdots`; `nh` and the shell aliases use that path to find the flake for future rebuilds.

For first-login steps, see [Everyday use](usage.md#first-login).
