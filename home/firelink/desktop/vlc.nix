{ pkgs, ... }:

{
  # VLC from nixpkgs is built with libupnp, so DLNA/UPnP servers on the LAN
  # show up under "Local Network > Universal Plug'n'Play" in the playlist
  # sidebar (View > Playlist). The firewall side is in hosts/firelink/network.nix.
  home.packages = [ pkgs.vlc ];
}
