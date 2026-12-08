{
  description = "Nix configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs";
    nix-darwin.url = "github:lnl7/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixpkgs-nixos.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs-nixos";
    lanzaboote.url = "github:nix-community/lanzaboote/v1.2.0";
    lanzaboote.inputs.nixpkgs.follows = "nixpkgs-nixos";
  };

  outputs = { self, nixpkgs, nix-darwin, home-manager, nixpkgs-nixos, nixpkgs-unstable, disko, lanzaboote, ... }: let
    system = "aarch64-darwin";
    pkgs = import nixpkgs {
      inherit system;
      config = { allowUnfree = true; };
    };
    darwinSystem = nix-darwin.lib.darwinSystem;
  in {
    darwinConfigurations = {
      lothric = darwinSystem {
        inherit system;

        specialArgs = { inherit pkgs; };

        modules = [
          ./nix/hosts/lothric/configuration.nix
          home-manager.darwinModules.home-manager
          {
            nixpkgs.config = { allowUnfree = true; };

            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.samuel = import ./nix/home/home.nix;
          }
        ];
      };
    };

    nixosConfigurations = {
      firelink = nixpkgs-nixos.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          # claude-code moves faster than the stable channel, so pull it from unstable.
          unstable = import nixpkgs-unstable {
            system = "x86_64-linux";
            config.allowUnfree = true;
          };
        };
        modules = [
          disko.nixosModules.disko
          lanzaboote.nixosModules.lanzaboote
          ./nix/hosts/firelink
        ];
      };
    };
  };
}
