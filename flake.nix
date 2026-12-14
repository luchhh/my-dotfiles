{
  description = "Luis's dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
  };

  outputs =
    {
      nixpkgs,
      home-manager,
      nix-flatpak,
      ...
    }:
    {
      homeConfigurations."luchhh@gg" = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          system = "x86_64-linux";
          # terraform
          config.allowUnfree = true;
        };
        modules = [
          nix-flatpak.homeManagerModules.nix-flatpak
          ./home/common.nix
          ./home/linux.nix
          ./hosts/gg.nix
        ];
      };
    };
}
