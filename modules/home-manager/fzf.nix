{
  pkgs,
  lib,
  ...
}: let
  fd = lib.getExe pkgs.fd;
  defaultCommand = "${fd} -H --type f";
in {
  programs.fzf = {
    enable = true;
    inherit defaultCommand;
    defaultOptions = ["--height 50%"];
    fileWidget = {
      command = defaultCommand;
      options = [
        "--preview '${lib.getExe pkgs.bat} --color=always --plain --line-range=:200 {}'"
      ];
    };
    changeDirWidget = {
      command = "${fd} -H --type d";
      options = ["--preview '${pkgs.tree}/bin/tree -C {} | head -200'"];
    };
  };
}
