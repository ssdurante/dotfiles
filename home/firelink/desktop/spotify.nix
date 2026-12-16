{ pkgs, ... }:

{
  # Runs natively on Wayland through NIXOS_OZONE_WL (hosts/firelink/desktop.nix).
  # The ports for Spotify Connect and local file sync are in
  # hosts/firelink/network.nix.
  home.packages = [ pkgs.spotify ];
}
