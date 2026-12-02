{
  description = "Nix Darwin Configuration";

  inputs = {
    # package repos
    stable.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    app-nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixos-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    # system management
    doom-emacs = {
      url = "github:marienz/nix-doom-emacs-unstraightened";
      inputs.nixpkgs.follows = "nixpkgs";
    };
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
  };

  outputs = {
    self,
    darwin,
    home-manager,
    nixpkgs,
    ...
  } @ inputs: let
    # getEnv needs --impure.
    username = let
      sudoUser = builtins.getEnv "SUDO_USER";
      user =
        if sudoUser != ""
        then sudoUser
        else builtins.getEnv "USER";
    in
      if user == "" || user == "root"
      then throw "username unknown, build with --impure"
      else user;
    machine = {
      inherit username;
      homeDirectory = "/Users/${username}";
    };
  in {
    darwinConfigurations.default = darwin.lib.darwinSystem {
      system = "aarch64-darwin";
      modules = [
        home-manager.darwinModules.home-manager
        {
          home-manager.extraSpecialArgs = {
            inherit self inputs nixpkgs machine;
          };
        }
        ./modules/darwin
        ./profiles/main.nix
        {user.name = username;}
      ];
      specialArgs = {inherit self inputs nixpkgs machine;};
    };

    homeConfigurations.default = home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs {
        system = "aarch64-darwin";
      };
      modules = [
        ./modules/home-manager
        {
          home = {
            inherit (machine) username homeDirectory;
            sessionVariables = {
              NIX_PATH = "nixpkgs=${nixpkgs}";
            };
          };
        }
        ./profiles/home-manager/main.nix
      ];
      extraSpecialArgs = {inherit self inputs nixpkgs machine;};
    };
  };
}
