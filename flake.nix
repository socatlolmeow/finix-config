{
  description = "finix + home-manager + stylix";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    finix.url = "github:finix-community/finix";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixcord.url = "github:4evy/nixcord";

    # NvChad base46 palettes as Emacs themes (plain *-theme.el files)
    base46-emacs = {
      url = "github:socatlolmeow/base46-emacs";
      flake = false;
    };

  };

  outputs =
    {
      nixpkgs,
      finix,
      home-manager,
      stylix,
      ...
    }@inputs:
    let
      vars = import ./vars.nix;
      system = "x86_64-linux";

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      nixosConfigurations.${vars.host} = finix.lib.finixSystem {
        inherit (pkgs) lib;

        modules = [
          { nixpkgs.pkgs = pkgs; }

          inputs.finix.nixosModules.udev

          ./hosts/finix
        ];
      };

      homeConfigurations.${vars.username} = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        extraSpecialArgs = { inherit inputs; };

        modules = [
          stylix.homeModules.stylix
          inputs.nixcord.homeModules.nixcord

          ./home
        ];
      };
    };
}
