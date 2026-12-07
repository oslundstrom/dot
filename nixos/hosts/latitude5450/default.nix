# Dell Latitude 5450
# hardware.nix: generate on the machine with
#   nixos-generate-config --root /mnt --show-hardware-config > hardware.nix
{ ... }:

{
  imports = [ ./hardware.nix ];

  # Display: 14" 1920x1080 panel: 150% scaling
  services.xserver.dpi = 144;

  networking.hostName = "latitude5450";

  # Encrypted swap: a file on the LUKS root (size in MiB)
  swapDevices = [ { device = "/var/lib/swapfile"; size = 16 * 1024; } ];

  # Release of the first install on this machine; do not change.
  system.stateVersion = "26.11";
}
