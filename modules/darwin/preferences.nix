{config, lib, ...}: let
  user = lib.escapeShellArg config.system.primaryUser;
  global = config.system.defaults.NSGlobalDomain;
in {
  networking.applicationFirewall = {
    enable = true;
    enableStealthMode = true;
  };

  system.defaults = {
    ".GlobalPreferences" = {
      "com.apple.mouse.scaling" = 0.5; # 0.0 to 3.0
    };

    # nix-darwin doesn't have an option for this yet.
    CustomUserPreferences = {
      ".GlobalPreferences" = {
        "com.apple.mouse.linear" = 1; # no acceleration, Sonoma and later
      };
    };

    loginwindow = {
      GuestEnabled = false;
      SHOWFULLNAME = false;
    };

    NSGlobalDomain = {
      ApplePressAndHoldEnabled = false;
      InitialKeyRepeat = 15;
      KeyRepeat = 2;
      AppleShowAllFiles = true;
      AppleShowAllExtensions = true;
      AppleShowScrollBars = "Automatic";
      NSAutomaticCapitalizationEnabled = true;
      NSAutomaticSpellingCorrectionEnabled = true;
      "com.apple.swipescrolldirection" = false;
      "com.apple.mouse.tapBehavior" = 1;
      "com.apple.trackpad.enableSecondaryClick" = true;
      _HIHideMenuBar = false;
    };

    finder = {
      AppleShowAllExtensions = true;
      FXEnableExtensionChangeWarning = true;
      _FXShowPosixPathInTitle = true;
    };

    trackpad = {
      # 0 silent, 1 default
      ActuationStrength = 0;
      Clicking = true;
      Dragging = true;
      # 0 lightest, 2 heaviest
      FirstClickThreshold = 1;
      # force click, 0 lightest, 2 heaviest
      SecondClickThreshold = 1;
      TrackpadRightClick = true;
      TrackpadCornerSecondaryClick = 0;
    };

    dock = {
      autohide = true;
      autohide-delay = 0.0;
      autohide-time-modifier = 1.0;
      tilesize = 50;
      static-only = false;
      showhidden = false;
      show-recents = false;
      show-process-indicators = true;
      orientation = "bottom";
      mru-spaces = false;
    };
  };

  system.activationScripts.userDefaults.text = lib.mkAfter ''
    trackpad_user=${user}
    trackpad_uid="$(id -u -- "$trackpad_user")"
    if /bin/launchctl print "gui/$trackpad_uid" >/dev/null 2>&1; then
      # macOS also reads these trackpad preferences from the current host.
      /bin/launchctl asuser "$trackpad_uid" /usr/bin/sudo -H -u "$trackpad_user" -- \
        /usr/bin/defaults -currentHost write -g com.apple.mouse.tapBehavior -int ${toString global."com.apple.mouse.tapBehavior"}
      /bin/launchctl asuser "$trackpad_uid" /usr/bin/sudo -H -u "$trackpad_user" -- \
        /usr/bin/defaults -currentHost write -g com.apple.trackpad.enableSecondaryClick -bool ${lib.boolToString global."com.apple.trackpad.enableSecondaryClick"}

      if ! /bin/launchctl asuser "$trackpad_uid" /usr/bin/sudo -H -u "$trackpad_user" -- \
        /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u; then
        echo "Could not refresh input settings in the current session. They will be read at the next login." >&2
      fi
    fi
  '';

  system.keyboard = {
    enableKeyMapping = true;
    remapCapsLockToControl = true;
  };
}
