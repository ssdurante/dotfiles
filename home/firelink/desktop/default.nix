{ pkgs, ... }:

{
  imports = [
    ./hyprland.nix
    ./waybar.nix
    ./firefox.nix
    ./chrome.nix
    ./webpki.nix
    ./obsidian.nix
    ./ghostty.nix
    ./zed.nix
    ./airpods.nix
    ./vlc.nix
    ./spotify.nix
  ];

  home.packages = with pkgs; [
    nautilus
    pavucontrol

    # Desktop pieces Hyprland leaves to you.
    grimblast
    hyprpicker # lets grimblast freeze the screen
    satty # screenshot annotation
    wl-clipboard
    playerctl
    adwaita-icon-theme
  ];

  # Notifications, started by D-Bus on the first one.
  services.mako.enable = true;

  # GTK apps read their monospace font from dconf.
  dconf.settings."org/gnome/desktop/interface".monospace-font-name = "Iosevka Nerd Font 11";

  # ' + c = ç (see the file).
  home.file.".XCompose".source = ./hypr/XCompose;

  home.file."Pictures/Screenshots/.keep".text = "";
}
