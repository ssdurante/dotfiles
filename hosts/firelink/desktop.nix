{ config, pkgs, ... }:

{
  # System side of the Hyprland desktop. The session's own config (Hyprland,
  # waybar, Firefox, Ghostty...) is in home/firelink/desktop.
  programs.hyprland.enable = true;

  # Text login on tty1 that starts Hyprland; GDM would pull GNOME back in.
  services.greetd = {
    enable = true;
    settings.default_session.command =
      "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --cmd ${config.programs.hyprland.package}/bin/start-hyprland";
  };

  # Lock screen (PAM); also enables the hypridle user service, which reads
  # ~/.config/hypr/hypridle.conf.
  programs.hyprlock.enable = true;

  # Secret Service for apps that store logins (Zed, browsers), unlocked with
  # the login password.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;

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

  # Bluetooth (Realtek radio on USB); PipeWire/WirePlumber pick up headphones
  # like the AirPods Max as audio devices on their own.
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  # Headphone taps (play/pause/skip) need an AVRCP player on our side; this
  # gives them a stand-in that forwards to MPRIS. No mpris-proxy alongside it.
  services.pipewire.wireplumber.extraConfig."51-bluez-avrcp" = {
    "monitor.bluez.properties" = {
      "bluez5.dummy-avrcp-player" = true;
    };
  };

  # Chrome extensions, through the policy in /etc/opt/chrome (Chrome itself is
  # in home/firelink/desktop/chrome.nix). Installed like normal ones, so they
  # can still be turned off.
  programs.chromium = {
    enable = true;
    extraOpts.ExtensionSettings = {
      # Claude in Chrome
      "fcoeoabgfenejglbffodgkkbkcdhcgfn" = {
        installation_mode = "normal_installed";
        update_url = "https://clients2.google.com/service/update2/crx";
      };
      # Web PKI (its native app is in home/firelink/desktop/webpki.nix)
      "dcngeagmmhegagicpcmpinaoklddcgon" = {
        installation_mode = "normal_installed";
        update_url = "https://clients2.google.com/service/update2/crx";
      };
    };
  };

  # Home Manager writes GTK settings (like the monospace font) through dconf.
  programs.dconf.enable = true;

  fonts.packages = [ pkgs.nerd-fonts.iosevka ];
  fonts.fontconfig.defaultFonts.monospace = [ "Iosevka Nerd Font" ];
}
