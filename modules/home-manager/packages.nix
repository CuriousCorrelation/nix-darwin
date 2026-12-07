{pkgs, ...}: {
  home = {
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
