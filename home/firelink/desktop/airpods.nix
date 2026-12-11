{ pkgs, ... }:

{
  # LibrePods: AirPods noise control, battery and ear detection from Linux.
  # Lives in the waybar tray; librepods-ctl switches modes from the terminal
  # (noise:anc, noise:transparency, noise:off).
  home.packages = [ pkgs.librepods ];

  # Started with the session like waybar, and after it so the tray icon has
  # somewhere to go. Its own "start at login" toggle writes an XDG autostart
  # file that Hyprland ignores, so it's done here instead.
  systemd.user.services.librepods = {
    Unit = {
      Description = "LibrePods (AirPods control)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" "waybar.service" ];
    };
    Service = {
      ExecStart = "${pkgs.librepods}/bin/librepods --hide";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
