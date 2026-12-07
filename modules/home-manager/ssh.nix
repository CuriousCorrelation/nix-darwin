{config, lib, ...}: let
  cfg = config.githubAccounts;
  github = key: {
    User = "git";
    IdentityFile = "~/${key}";
    IdentitiesOnly = true;
    AddKeysToAgent = true;
    IgnoreUnknown = "UseKeychain";
    UseKeychain = true;
  };
  main = cfg.accounts.${cfg.main};
  others = lib.filterAttrs (l: _: l != cfg.main) cfg.accounts;
in {
  programs.ssh = lib.mkIf (cfg != null) {
    enable = true;
    enableDefaultConfig = false;
    includes = ["config.d/*"];
    settings =
      {
        "github.com" = github main.key // {HostName = "github.com";};
        "ssh.github.com" =
          github main.key
          // {
            HostName = "ssh.github.com";
            Port = 443;
          };
      }
      // lib.mapAttrs' (_: a: lib.nameValuePair a.host (github a.key // {HostName = "github.com";})) others;
  };
}
