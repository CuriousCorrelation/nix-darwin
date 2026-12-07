{pkgs, ...}: {
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    enableBashCompletion = true;
  };

  environment.shells = with pkgs; [bash zsh];
}
