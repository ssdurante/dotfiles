{ inputs, ... }:

{
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    trusted-users = [ "root" "@wheel" ];

    # When free space drops below 5 GiB mid-build, collect garbage until
    # 20 GiB are free, so a big build can't fill the 128 GB SSD between the
    # weekly GCs.
    min-free = 5 * 1024 * 1024 * 1024;
    max-free = 20 * 1024 * 1024 * 1024;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  # `nixpkgs` is already pinned to the system's nixpkgs by nixosSystem; this
  # adds `nix shell unstable#foo` against the locked unstable.
  nix.registry.unstable.flake = inputs.nixpkgs-unstable;

  nixpkgs.config.allowUnfree = true;
}
