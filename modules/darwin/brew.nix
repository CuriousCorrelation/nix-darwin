{pkgs, ...}: {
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
      "caffeine"
      "firefox"
      "google-chrome"
      "mac-mouse-fix"
      "obsidian"
      "ollama-app"
      "signal"
      "slack"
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

  launchd.user.agents.caffeine.serviceConfig = {
    ProgramArguments = ["/usr/bin/open" "-a" "Caffeine"];
    RunAtLoad = true;
  };
}
