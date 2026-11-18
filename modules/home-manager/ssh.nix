{inputs, ...}: let
  accounts = import "${inputs.gh-allow}/accounts.nix";
  github = key: {
    User = "git";
    IdentityFile = "~/${key}";
    IdentitiesOnly = true;
    AddKeysToAgent = true;
    IgnoreUnknown = "UseKeychain";
    UseKeychain = true;
  };
in {
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = ["config.d/*"];
    settings = {
      "github.com" = github accounts.personal.key // {HostName = "github.com";};
      "ssh.github.com" =
        github accounts.personal.key
        // {
          HostName = "ssh.github.com";
          Port = 443;
        };
      ${accounts.work.host} = github accounts.work.key // {HostName = "github.com";};
    };
  };
}
