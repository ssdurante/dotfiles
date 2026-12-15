{ inputs, pkgs, unstable, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./disko.nix
    ./boot.nix
    ./network.nix
    ./ssh.nix
    ./desktop.nix
    ./rust.nix
    ./docker.nix
    ../../modules/nix.nix
    ../../modules/generation.nix
    inputs.disko.nixosModules.disko
    inputs.home-manager-nixos.nixosModules.home-manager
  ];

  hardware.enableRedistributableFirmware = true;

  time.timeZone = "America/Sao_Paulo";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  users.users.samuel = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDhKErNrjAqFHrLHJvBh2Ryj1QBzOD7YxQgCFjApXFfd samuel@mac"
    ];
  };
  security.sudo.wheelNeedsPassword = false;

  # Login shell; the user's zsh config itself is in home/firelink/shell.nix.
  # Home Manager runs compinit, so skip the system-wide one.
  programs.zsh = {
    enable = true;
    enableGlobalCompInit = false;
  };

  # Everything in samuel's home comes from home/firelink. Files it replaces
  # the first time are kept next to them as *.hm-backup.
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit inputs unstable; };
    sharedModules = [ inputs.opnix.homeManagerModules.default ];
    users.samuel = import ../../home/firelink;
  };

  # Pin GitHub's host key so the first clone doesn't prompt.
  programs.ssh.knownHosts."github.com".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";

  services.fstrim.enable = true;
  services.btrfs.autoScrub.enable = true;

  environment.systemPackages = with pkgs; [
    ghostty.terminfo
    unstable.claude-code
    unstable.pi-coding-agent
    unstable.opencode
    git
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
