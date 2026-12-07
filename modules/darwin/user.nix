{
  config,
  lib,
  options,
  pkgs,
  ...
}:
# From https://github.com/i077/system
let
  inherit (lib) mkAliasDefinitions mkOption types;
in {
  options = {
    user = mkOption {
      description = "Primary user configuration";
      type = types.attrs;
      default = {};
    };

    hm = mkOption {
      type = types.attrs;
      default = {};
    };
  };

  config = {
    # hm -> home-manager.users.<primary user>
    home-manager.users.${config.user.name} = mkAliasDefinitions options.hm;

    # user -> users.users.<primary user>
    users.users.${config.user.name} = mkAliasDefinitions options.user;

    user = {
      home = "/Users/${config.user.name}";
      shell = pkgs.zsh;
    };
  };
}
