{machine, ...}: let
  accountsFile = "${machine.homeDirectory}/.config/gh-allow/accounts.nix";
in {
  githubAccounts =
    if builtins.pathExists accountsFile
    then import accountsFile
    else null;
}
