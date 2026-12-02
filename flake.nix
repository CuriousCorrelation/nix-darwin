{
  description = "Nix Darwin Configuration";

  inputs = {
    # package repos
    stable.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nixos-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    devenv = {
      url = "github:cachix/devenv/v2.0.3";
    };

    # system management
    nixos-hardware.url = "github:nixos/nixos-hardware";
    darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:Mic92/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # shell stuff
    flake-utils.url = "github:numtide/flake-utils";
    treefmt-nix.url = "github:numtide/treefmt-nix";

    # GitHub accounts and their directories, kept outside this repo
    gh-allow = {
      url = "path:/Users/curiouscorrelation/.config/gh-allow";
      flake = false;
    };
  };

  outputs = {
    self,
    darwin,
    home-manager,
    nixpkgs,
    ...
  } @ inputs: {
    darwinConfigurations."Curiouss-MacBook-Pro" = darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      modules = [
        home-manager.darwinModules.home-manager
        {
          home-manager.extraSpecialArgs = {
            inherit self inputs nixpkgs;
          };
        }
        ./modules/darwin
        ./profiles/main.nix
      ];
      specialArgs = {inherit self inputs nixpkgs;};
    };

    homeConfigurations."Curiouss-MacBook-Pro" = home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs {
        system = "aarch64-darwin";
      };
      modules = [
        ./modules/home-manager
        {
          home = {
            username = "curiouscorrelation";
            homeDirectory = "/Users/curiouscorrelation";
            sessionVariables = {
              NIX_PATH = "nixpkgs=${nixpkgs}";
            };
          };
        }
        ./profiles/home-manager/main.nix
      ];
      extraSpecialArgs = {inherit self inputs nixpkgs;};
    };
  };
}
