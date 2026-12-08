{ inputs, lib, pkgs, ... }:

{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  boot.loader.efi.canTouchEfiVariables = true;

  # Lanzaboote replaces the systemd-boot module: it installs a signed
  # systemd-boot plus one signed UKI per generation onto the ESP.
  boot.loader.systemd-boot.enable = lib.mkForce false;

  boot.lanzaboote = {
    enable = true;
    # Keys created once with `sudo sbctl create-keys`; never commit them.
    pkiBundle = "/var/lib/sbctl";
    configurationLimit = 10;
  };

  # Inspect / verify / enroll Secure Boot keys.
  environment.systemPackages = [ pkgs.sbctl ];
}
