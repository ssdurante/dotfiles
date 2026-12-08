{ pkgs, ... }:

{
  home.packages = [ pkgs.zellij ];

  # Same config as the Mac.
  xdg.configFile."zellij".source = ../../config/zellij;
}
