# NixOS home serven on the Steam Deck 

A headless NixOS setup for the Steam Deck: no GUI, SSH access only. The Valve kernel & Deck firmware come from [Jovian-NixOS](https://github.com/Jovian-Experiments/Jovian-NixOS). By default NixOS is installed on a separate SSD & SteamOS on the internal drive is left untouched.

<p align="center">
  <img src="img/example1.jpg" alt="fastfetch on the Deck screen" width="49%">
  <img src="img/example2.jpg" alt="bottom started over SSH on the Deck screen" width="49%">
</p>

## Requirements

- Steam Deck
- USB flash drive 
- USB-C dock with Power Delivery
- External USB-C SSD (recommended)
- USB keyboard (optional)

## Your configuration

Username, time zone & SSH key live in `local.nix` in the root of the repository. Edit the file on the installer:
```nix
{
  username = "your_login";
  timeZone = "Europe/Berlin";
  sshKeys = [ "ssh-ed25519 AAAA... you@laptop" ];
}
```

## Installation with keyboard

1. Download the NixOS minimal ISO (x86_64) & write it to a USB flash drive
2. Plug in the flash drive & open the Boot Manager, then select the flash drive
3. Connect to Wi-Fi: `nmcli device wifi connect "<SSID>" password "<password>"`
4. Find the target SSD: `lsblk -o NAME,SIZE,MODEL,SERIAL,TRAN`.
   Do not touch the internal drive (usually `nvme0n1`), it contains SteamOS. Use the model, serial number & `TRAN=usb` to identify your SSD.
   ```bash
   ls -l /dev/disk/by-id/ | grep -v part
   DISK=/dev/disk/by-id/<ssd>
   ```
5. Partition & format the SSD:
   ```bash
   sudo parted $DISK -- mklabel gpt
   sudo parted $DISK -- mkpart ESP fat32 1MiB 1GiB
   sudo parted $DISK -- set 1 esp on
   sudo parted $DISK -- mkpart root ext4 1GiB 100%
   sudo udevadm settle
   sudo mkfs.fat -F 32 -n NIXBOOT $DISK-part1
   sudo mkfs.ext4 -L NIXROOT $DISK-part2
   sudo mount -t ext4 /dev/disk/by-label/NIXROOT /mnt
   sudo mount --mkdir -t vfat /dev/disk/by-label/NIXBOOT /mnt/boot
   ```
6. Get the configuration & fill in `local.nix`:
   ```bash
   sudo git clone https://github.com/Jadedboat780/nixos-steam-deck /mnt/etc/nixos
   sudo vim /mnt/etc/nixos/local.nix
   ```
7. Create the Wi-Fi credentials file, so the Deck can connect after reboot:
   ```bash
   sudo mkdir -p /mnt/var/lib/secrets
   sudo tee /mnt/var/lib/secrets/wifi.env >/dev/null <<EOF
   WIFI_SSID=<SSID>
   WIFI_PSK=<password>
   EOF
   sudo chmod 600 /mnt/var/lib/secrets/wifi.env
   ```
8. Install & reboot:
    ```bash
    sudo nixos-install --root /mnt --no-root-passwd --flake path:/mnt/etc/nixos#deck
    sudo nixos-enter --root /mnt -c 'passwd <username>'
    sudo reboot
    ```
    The first installation takes several hours: the Valve kernel is built from source. Keep the Deck on the charger.
    If you install over SSH, run it in the background so a dropped connection doesn't stop it:
    ```bash
    sudo nohup nixos-install --root /mnt --no-root-passwd --flake path:/mnt/etc/nixos#deck > /tmp/install.log 2>&1 &
    tail -f /tmp/install.log
    ```
9. The Deck boots SteamOS by default. To start NixOS, open Boot Manager & select the SSD.

## Installation without keyboard

The installer image is built with your SSH key & Wi-Fi profile, so the Deck connects to the network by itself & you install over SSH from a laptop.

1. Fill in `local.nix` on the laptop
2. Build the image (Wi-Fi credentials are passed via env, hence `--impure`):
   ```bash
   read -rp "SSID: " WIFI_SSID; read -rsp "Password: " WIFI_PSK; export WIFI_SSID WIFI_PSK

   # with Nix
   nix build --impure .#nixosConfigurations.installer.config.system.build.isoImage

   # without Nix, in Docker
   docker run --rm -e WIFI_SSID -e WIFI_PSK -v deck-nix:/nix -v "$PWD":/src -w /src nixos/nix \
     nix --extra-experimental-features "nix-command flakes" build --impure \
     .#nixosConfigurations.installer.config.system.build.isoImage -o /nix/installer-result
   docker run --rm -v deck-nix:/nix -v "$PWD":/out nixos/nix sh -c 'cp -L /nix/installer-result/iso/*.iso /out/'
   ```
3. Write the image to a USB flash drive & verify it:
   ```bash
   sudo dd if=<file>.iso of=/dev/sdX bs=4M conv=fsync status=progress && sync
   sudo cmp -n $(stat -c %s <file>.iso) <file>.iso /dev/sdX && echo OK
   ```
4. Boot the Deck from the flash drive, find its address (router or `nmap -sn <subnet>`) & connect: `ssh nixos@<address>`
5. Continue with [Installation](#installation-with-keyboard) from step 4

## After installation

- Connect: `ssh <username>@deck.local`
- Move the configuration to `~/steamdeck-nixos`, `nh` looks for it there:
  ```bash
  cp -r /etc/nixos ~/steamdeck-nixos
  sudo rm -rf /etc/nixos
  ```
- Tailscale: `sudo tailscale up`
- Battery: `cat /sys/class/hwmon/hwmon*/max_battery_charge_level` should print `80`
- Deck screen: shows `fastfetch` & blanks after a minute. `ssh <username>@deck.local 'command'` shows the command & its output on the screen, `ssh -t ... 'command'` shows it in tmux
- Containers: Podman

## Updating

On the Deck:
```bash
nh os switch            # apply changes
nh os switch --update   # update flake.lock
```

If the Valve kernel changes, it's built from source again.
