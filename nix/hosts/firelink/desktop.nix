{ config, pkgs, ... }:

let
  monoFont = "Iosevka Nerd Font";

  # Ghostty and Zed ship their own default fonts and ignore fontconfig's
  # monospace alias, so they need the font set explicitly.
  ghosttyConfig = pkgs.writeText "config.ghostty" ''
    font-family = "${monoFont}"
  '';
in
{
  # Hyprland on Wayland for using firelink directly at the machine. Its
  # config lives in ./hypr and is linked into ~/.config below.
  programs.hyprland.enable = true;

  # Text login on tty1 that starts Hyprland; GDM would pull GNOME back in.
  services.greetd = {
    enable = true;
    settings.default_session.command =
      "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --cmd ${config.programs.hyprland.package}/bin/start-hyprland";
  };

  # Lock screen; also enables the hypridle user service (hypr/hypridle.conf).
  programs.hyprlock.enable = true;

  # Secret Service for apps that store logins (Zed, browsers), unlocked with
  # the login password.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

  # Polkit prompts for GUI apps, started from hyprland.lua.
  systemd.packages = [ pkgs.hyprpolkitagent ];

  # File picker for portals (Hyprland's own portal covers screen sharing).
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  # Electron / Chromium apps run natively on Wayland.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # firelink is still a server: never sleep, or SSH and anything running
  # would drop.
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  # amdgpu (RX 7600) is in the mainline kernel; this pulls in Mesa + Vulkan.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;

  # Extensions come from AMO through enterprise policy, so Firefox installs
  # and updates them itself.
  programs.firefox = {
    enable = true;
    policies.ExtensionSettings = {
      # Multi-Account Containers
      "@testpilot-containers" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/multi-account-containers/latest.xpi";
      };
      # 1Password
      "{d634138d-c276-4fc8-924b-40a0ea21d284}" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/1password-x-password-manager/latest.xpi";
      };
    };
  };

  # GTK apps read their monospace font from dconf.
  programs.dconf.enable = true;
  programs.dconf.profiles.user.databases = [{
    settings."org/gnome/desktop/interface".monospace-font-name = "${monoFont} 11";
  }];

  environment.systemPackages = with pkgs; [
    ghostty
    nautilus
    pavucontrol
    zed-editor
    # nixpkgs names the CLI `zeditor`; expose the usual `zed` too.
    (runCommand "zed-cli" { } ''
      mkdir -p $out/bin
      ln -s ${zed-editor}/bin/zeditor $out/bin/zed
    '')

    # Desktop pieces Hyprland leaves to you.
    waybar
    fuzzel
    mako
    grimblast
    wl-clipboard
    playerctl
    adwaita-icon-theme
  ];

  fonts.packages = [ pkgs.nerd-fonts.iosevka ];
  fonts.fontconfig.defaultFonts.monospace = [ monoFont ];

  systemd.tmpfiles.rules = [
    "L+ /home/samuel/.config/ghostty/config.ghostty - - - - ${ghosttyConfig}"
    # Zed rewrites settings.json from its UI, so only seed it when missing
    # instead of symlinking a read-only file from the store.
    "d /home/samuel/.config/zed 0755 samuel users -"
    ''f /home/samuel/.config/zed/settings.json 0644 samuel users - {"buffer_font_family": "${monoFont}", "terminal": {"font_family": "${monoFont}"}}''
    "d /home/samuel/.config/hypr 0755 samuel users -"
    "L+ /home/samuel/.config/hypr/hyprland.lua - - - - ${./hypr/hyprland.lua}"
    "L+ /home/samuel/.config/hypr/hypridle.conf - - - - ${./hypr/hypridle.conf}"
    "L+ /home/samuel/.config/hypr/hyprlock.conf - - - - ${./hypr/hyprlock.conf}"
    "d /home/samuel/.config/waybar 0755 samuel users -"
    "L+ /home/samuel/.config/waybar/config.jsonc - - - - ${./hypr/waybar.jsonc}"
    "L+ /home/samuel/.XCompose - - - - ${./hypr/XCompose}"
    "d /home/samuel/Pictures/Screenshots 0755 samuel users -"
  ];
}
