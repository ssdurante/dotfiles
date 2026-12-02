{ pkgs, ... }:

let
  # Windows-style bottom taskbar (Dash to Panel defaults to the bottom edge)
  # plus tray icons for apps that use them.
  extensions = with pkgs.gnomeExtensions; [
    dash-to-panel
    appindicator
  ];
in
{
  # GNOME on Wayland for using firelink directly at the machine.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # firelink is still a server: GDM suspends the machine after ~20 min idle at
  # the login screen by default, which would drop SSH and anything running.
  services.displayManager.gdm.autoSuspend = false;
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  # The GNOME module turns NetworkManager on by default; keep the existing
  # dhcpcd setup so the SSH address doesn't change under us.
  networking.networkmanager.enable = false;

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

  services.xserver.xkb.layout = "us";

  environment.gnome.excludePackages = with pkgs; [
    epiphany
    geary
    gnome-tour
    gnome-music
    totem
  ];

  # System-wide defaults (not locks): changing them in GNOME still works.
  programs.dconf.profiles.user.databases = [{
    settings = {
      "org/gnome/shell" = {
        enabled-extensions = map (e: e.extensionUuid) extensions;
      };
      "org/gnome/desktop/wm/preferences" = {
        button-layout = "appmenu:minimize,maximize,close";
      };
    };
  }];

  environment.systemPackages = with pkgs; [
    ghostty
    firefox
    gnome-tweaks
    zed-editor
  ] ++ extensions;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];
}
