{ ... }:

{
  # SSH answers only on the tailnet: port 22 opens on tailscale0 alone, so the
  # LAN never sees it. Key-only, from ~/.ssh/authorized_keys set in default.nix.
  services.openssh = {
    enable = true;
    openFirewall = false;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "samuel" ];
      MaxAuthTries = 3;
      LoginGraceTime = 30;
    };
  };

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 ];
}
