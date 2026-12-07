# Dell XPS 13 9350
{ ... }:

{
  imports = [ ./hardware.nix ];

  # Display: 13.3" 3200x1800 panel
  services.xserver.dpi = 277;

  networking.hostName = "xps9350";

  # Sound: prefer HDA Intel, disable PC speaker
  boot.extraModprobeConfig = ''
    options snd slots=snd-hda-intel
  '';
  boot.blacklistedKernelModules = [ "snd_pcsp" ];

  # Release of the first install on this machine; do not change.
  system.stateVersion = "23.11";
}
