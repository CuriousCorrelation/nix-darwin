{machine, ...}: let
  accountsFile = "${machine.homeDirectory}/.config/gh-allow/accounts.nix";
in {
  programs.git.settings = {
    user.email = "curiouscorrelation@gmail.com";
    user.name = "curiouscorrelation";
  };

  githubAccounts =
    if builtins.pathExists accountsFile
    then import accountsFile
    else null;
}
