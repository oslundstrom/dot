{ config, pkgs, lib, options, ... }:

with lib;
let
  # Location of this repo's checkout. Dotfiles link here (not into the Nix
  # store), so edits take effect without a rebuild.
  repo = "${config.home.homeDirectory}/git/dot";
  link = path: config.lib.file.mkOutOfStoreSymlink "${repo}/dot/${path}";
in
{
  # Dotfiles in ~
  home.file = {
    ".Xmodmap".source = link "Xmodmap";
    ".bashrc".source = link "bashrc";
    ".gitconfig".source = link "gitconfig";
    ".screenrc".source = link "screenrc";
    ".vimrc".source = link "vimrc";
    ".wezterm.lua".source = link "wezterm.lua";
    ".xinitrc".source = link "xinitrc";
    ".xsession".source = link "xsession";
  };

  # Dotfiles in ~/.config
  xdg.configFile = {
    "fish/config.fish".source = link "config/fish/config.fish";
    "i3/config".source = link "config/i3/config";
    "i3/status.sh".source = link "config/i3/status.sh";
    "i3status/config".source = link "config/i3status/config";
  };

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

