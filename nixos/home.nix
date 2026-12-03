{ config, pkgs, lib, options, ... }:

with lib;
with lib.campground;
let
  cfg = config.campground.apps.firefox;
in
{
  # Firefox configuration in Home Manager
  programs.firefox = {
    enable = true;
    profiles = {
      default = {
        id = 0;
        name = "default";
        isDefault = true;
        settings = {
          "browser.startup.homepage" = "https://duckduckgo.com";
          "browser.search.defaultenginename" = "DuckDuckGo";
          "browser.search.order.1" = "DuckDuckGo";
        };
        #extensions = with pkgs.nur.repos.rycee.firefox-addons; [
          #bitwarden
          #darkreader
          #vimium
        #];
      };
    };
  };

  # Hyprland configuration
  #xdg.configFile."hypr/hyprland.conf".text = ''
    #input "type:keyboard" {
      #xkb_options "ctrl:nocaps"
    #}
  #'';

  # Manage key remappings globally
  # services.xserver = {
    # enable = true;
    # layout = "us";
    # xkbOptions = "ctrl:nocaps";  # Caps Lock as Control
  # };
}

