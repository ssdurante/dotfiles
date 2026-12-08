{ unstable, ... }:

{
  imports = [
    ./secrets.nix
    ./git.nix
    ./shell.nix
    ./zellij.nix
    ./desktop
  ];

  home.username = "samuel";
  home.homeDirectory = "/home/samuel";

  home.stateVersion = "26.05";
}
