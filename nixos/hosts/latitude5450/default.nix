# Dell Latitude 5450
# hardware.nix: generate on the machine with
#   nixos-generate-config --root /mnt --show-hardware-config > hardware.nix
{ ... }:

{
  imports = [ ./hardware.nix ];

  networking.hostName = "latitude5450";

  # Release of the first install on this machine; do not change.
  system.stateVersion = "26.11";
}
