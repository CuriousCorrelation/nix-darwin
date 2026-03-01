{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    exiftool
  ];
  
  homebrew = {
    enable = true;
    global = {
      brewfile = true;
    };

    # CLI tools and utilities
    # brews = [
    #   "jnv"
    # ];

    # Taps (Third-party repositories)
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

    # Mac App Store apps
    masApps = {
      # Format: "appName" = app-id;
    };

    # Homebrew configuration and cleanup options
    onActivation = {
      autoUpdate = true;
      cleanup = "zap"; # Remove all unmanaged files
      upgrade = true;
    };
  };
}
