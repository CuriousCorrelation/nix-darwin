{
  config,
  pkgs,
  ...
}: let
  homeDir = config.home.homeDirectory;
in {
  imports = [
    ./alacritty.nix
    ./bat.nix
    ./fzf.nix
    ./git.nix
    ./ssh.nix
    ./wezterm.nix
    ./zsh.nix
  ];

  home = let
    nodePath = "${homeDir}/.node";
  in {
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

    packages = with pkgs; [
      devenv
      direnv
      colima
      docker-client
      docker-compose
      nerd-fonts.iosevka
      nerd-fonts.fira-code
      (aspellWithDicts (dicts: with dicts; [en]))
      ffmpeg
      mpv
      fastfetch
      lixPackageSets.stable.lix
      rsync
      shellcheck
      tree
      utm
      smartmontools
    ];
  };

  fonts.fontconfig.enable = true;

  programs = {
    home-manager = {
      enable = true;
    };
    dircolors.enable = true;
    htop.enable = true;
    jq.enable = true;
    man.enable = true;
    nix-index.enable = true;
    pandoc.enable = true;
    ripgrep.enable = true;
    starship.enable = true;
  };
}
