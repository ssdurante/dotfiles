{ pkgs, unstable, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ./secureboot.nix
    ./zsh.nix
    ./zellij.nix
    ./vim.nix
    ./git.nix
    ./desktop.nix
    ./keyboard.nix
    ./rust.nix
  ];

  networking.hostName = "firelink";
  networking.useDHCP = true;
  networking.firewall.enable = true;

  boot.loader.efi.canTouchEfiVariables = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    trusted-users = [ "root" "@wheel" ];
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  nixpkgs.config.allowUnfree = true;
  hardware.enableRedistributableFirmware = true;

  time.timeZone = "America/Sao_Paulo";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  users.users.samuel = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDhKErNrjAqFHrLHJvBh2Ryj1QBzOD7YxQgCFjApXFfd samuel@mac"
    ];
  };
  security.sudo.wheelNeedsPassword = false;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  services.fstrim.enable = true;
  services.btrfs.autoScrub.enable = true;

  environment.systemPackages = with pkgs; [
    ghostty.terminfo
    unstable.claude-code
    curl
    wget
    htop
    btop
    tmux
    jq
    python3
    pciutils
    usbutils
    smartmontools
    lm_sensors
  ];

  # cc-clip deploys an xclip shim with a hardcoded "#!/bin/bash" shebang, and
  # NixOS ships only /bin/sh. Without this the shim fails with "bad interpreter"
  # and image paste over SSH silently breaks on every cc-clip redeploy.
  systemd.tmpfiles.rules = [
    "L+ /bin/bash - - - - ${pkgs.bash}/bin/bash"
  ];

  system.stateVersion = "26.05";
}
