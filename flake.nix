{
  description = "Nix configuration";

  inputs = {
    # lothric (macOS)
    nixpkgs.url = "github:NixOS/nixpkgs";
    nix-darwin.url = "github:lnl7/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # firelink (NixOS)
    nixpkgs-nixos.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager-nixos.url = "github:nix-community/home-manager/release-26.05";
    home-manager-nixos.inputs.nixpkgs.follows = "nixpkgs-nixos";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs-nixos";
    lanzaboote.url = "github:nix-community/lanzaboote/v1.2.0";
    lanzaboote.inputs.nixpkgs.follows = "nixpkgs-nixos";
    # Secrets from 1Password, written at activation (home/firelink/secrets.nix).
    opnix.url = "github:brizzbuzz/opnix";
    opnix.inputs.nixpkgs.follows = "nixpkgs-nixos";
  };

  outputs = inputs@{ nixpkgs, nix-darwin, home-manager, nixpkgs-nixos, nixpkgs-unstable, ... }: let
    system = "aarch64-darwin";
    pkgs = import nixpkgs {
      inherit system;
      config = { allowUnfree = true; };
    };
  in {
    darwinConfigurations = {
      lothric = nix-darwin.lib.darwinSystem {
        inherit system;

        specialArgs = { inherit pkgs; };

        modules = [
          ./hosts/lothric
          home-manager.darwinModules.home-manager
          {
            nixpkgs.config = { allowUnfree = true; };

            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.samuel = import ./home/lothric;
          }
        ];
      };
    };

    nixosConfigurations = {
      firelink = nixpkgs-nixos.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
          # claude-code, pi and opencode move faster than the stable channel, so pull them from unstable.
          unstable = import nixpkgs-unstable {
            system = "x86_64-linux";
            config.allowUnfree = true;
          };
        };
        modules = [ ./hosts/firelink ];
      };
    };
  };
}
