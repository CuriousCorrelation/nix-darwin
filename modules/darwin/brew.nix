{config, lib, pkgs, ...}: let
  brew = lib.escapeShellArg "${config.homebrew.prefix}/bin/brew";
  brewUser = lib.escapeShellArg config.homebrew.user;
  oldCaffeineReceipt = lib.escapeShellArg "${config.homebrew.prefix}/Caskroom/caffeine/.metadata";
in {
  environment.systemPackages = with pkgs; [
    exiftool
  ];

  homebrew = {
    enable = true;
    global = {
      brewfile = true;
    };

    # brews = [
    #   "jnv"
    # ];

    taps = [
      "beeftornado/rmtree"
      "homebrew/bundle"
      "homebrew/services"
    ];

    casks = [
      "domzilla-caffeine"
      "mac-mouse-fix"
      "obsidian"
      "ollama-app"
      "signal"
      "stats"
    ];

    masApps = {
      # "appName" = app-id;
    };

    onActivation = {
      autoUpdate = true;
      cleanup = "zap";
      upgrade = true;
    };
  };

  # Both casks install Caffeine.app, so fetch the new one before removing the old.
  system.activationScripts.homebrew.text = lib.mkBefore ''
    if [ -d ${oldCaffeineReceipt} ]; then
      /usr/bin/sudo --user=${brewUser} --set-home -- /usr/bin/env HOMEBREW_NO_AUTO_UPDATE=1 ${brew} fetch --cask domzilla-caffeine
      /usr/bin/sudo --user=${brewUser} --set-home -- /usr/bin/env HOMEBREW_NO_AUTO_UPDATE=1 ${brew} uninstall --cask caffeine
    fi
  '';

  system.defaults.CustomUserPreferences."net.domzilla.caffeine" = {
    CAActivateAtLaunch = true;
    CAKeepAppsActive = true;
  };

  launchd.user.agents.caffeine.serviceConfig = {
    ProgramArguments = ["/usr/bin/open" "-a" "Caffeine"];
    RunAtLoad = true;
  };
}
