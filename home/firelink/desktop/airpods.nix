{ pkgs, ... }:

let
  # On connect LibrePods forces an A2DP profile, trying SBC-XQ first. SBC-XQ
  # is dual-channel SBC, and the AirPods Max play only one side of it. Try
  # plain "a2dp-sink" first instead: PipeWire gives it the best codec the
  # headphones have, AAC on AirPods.
  librepods = pkgs.librepods.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      substituteInPlace media/mediacontroller.cpp \
        --replace-fail \
          '{"a2dp-sink-sbc_xq", "a2dp-sink-sbc", "a2dp-sink"}' \
          '{"a2dp-sink", "a2dp-sink-sbc_xq", "a2dp-sink-sbc"}'
    '';
  });
in
{
  # LibrePods: AirPods noise control, battery and ear detection from Linux.
  # Lives in the waybar tray; librepods-ctl switches modes from the terminal
  # (noise:anc, noise:transparency, noise:off).
  home.packages = [ librepods ];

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
      ExecStart = "${librepods}/bin/librepods --hide";
      Restart = "on-failure";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
