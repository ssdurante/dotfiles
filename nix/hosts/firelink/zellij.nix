{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.zellij ];

  environment.etc."zellij".source = ../../../.config/zellij;
  environment.variables.ZELLIJ_CONFIG_DIR = "/etc/zellij";
}
