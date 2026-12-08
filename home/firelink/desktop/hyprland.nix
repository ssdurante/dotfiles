{ ... }:

{
  wayland.windowManager.hyprland = {
    enable = true;
    # Hyprland itself and its portal come from the system (hosts/firelink/desktop.nix).
    package = null;
    portalPackage = null;
    configType = "lua";
    extraConfig = builtins.readFile ./hypr/hyprland.lua;
    # On start, exports WAYLAND_DISPLAY & co. to systemd and starts
    # graphical-session.target, which brings up waybar, hypridle and the
    # polkit agent.
    systemd.enable = true;
    # Also for apps systemd / D-Bus starts, like Ghostty's single instance.
    systemd.variables = [
      "DISPLAY"
      "HYPRLAND_INSTANCE_SIGNATURE"
      "WAYLAND_DISPLAY"
      "XDG_CURRENT_DESKTOP"
      "XDG_SESSION_TYPE"
      "GTK_IM_MODULE"
    ];
  };

  # Polkit prompts for GUI apps.
  services.hyprpolkitagent.enable = true;

  # hypridle runs from the system's unit (programs.hyprlock), with this config.
  xdg.configFile."hypr/hypridle.conf".source = ./hypr/hypridle.conf;
  xdg.configFile."hypr/hyprlock.conf".source = ./hypr/hyprlock.conf;
}
