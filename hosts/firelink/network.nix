{ ... }:

{
  networking.hostName = "firelink";
  networking.useDHCP = true;
  networking.firewall.enable = true;

  # DLNA/UPnP discovery (VLC): servers answer VLC's SSDP search from port 1900
  # to a random port, which conntrack doesn't see as a reply, so let LAN
  # packets from 1900 in. 1900 itself gets the servers' periodic announcements.
  networking.firewall.interfaces.enp34s0.allowedUDPPorts = [ 1900 5353 ];
  # Spotify: syncs local files with phones on the LAN over 57621, and finds
  # Spotify Connect / Cast speakers over mDNS (5353 above).
  networking.firewall.interfaces.enp34s0.allowedTCPPorts = [ 57621 ];
  networking.firewall.extraCommands = ''
    iptables -A nixos-fw -i enp34s0 -p udp --sport 1900 -j nixos-fw-accept
  '';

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
