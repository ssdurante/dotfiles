{ ... }:

{
  networking.hostName = "firelink";
  networking.useDHCP = true;
  networking.firewall.enable = true;

  # Joins the tailnet; log in once with `sudo tailscale up`.
  services.tailscale = {
    enable = true;
    openFirewall = true;
    # Lets the tray icon (`tailscale systray`, started from hyprland.lua)
    # connect / disconnect without sudo.
    extraSetFlags = [ "--operator=samuel" ];
  };

  # MagicDNS (100.100.100.100) takes over DNS through resolved, like on the
  # Mac. The router hands out a dead DNS server first (192.168.100.163), and
  # resolved also stops waiting on it once it fails, instead of on every query.
  services.resolved.enable = true;
}
