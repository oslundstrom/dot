{ config, pkgs, lib, options, ... }:

with lib;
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


  # Manage key remappings globally
  # services.xserver = {
    # enable = true;
    # layout = "us";
    # xkbOptions = "ctrl:nocaps";  # Caps Lock as Control
  # };
}

