{config, ...}: let
  homeDir = config.home.homeDirectory;
  nodePath = "${homeDir}/.node";
in {
  home = {
    # Bump only after reading the Home Manager release notes.
    stateVersion = "22.05";
    sessionVariables = {
      EDITOR = "emacs";
      VISUAL = "emacs";
      CLICOLOR = 1;
      LSCOLORS = "ExFxBxDxCxegedabagacad";
      NODE_PATH = nodePath;
    };
    sessionPath = [
      "${homeDir}/.rye/shims"
      "${homeDir}/.rd/bin"
      "${homeDir}/.docker/bin"
      "${nodePath}/bin"
    ];
  };
}
