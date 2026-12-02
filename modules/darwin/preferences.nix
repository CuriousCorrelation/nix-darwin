{config, lib, ...}: let
  user = lib.escapeShellArg config.system.primaryUser;
  global = config.system.defaults.NSGlobalDomain;
in {
  # firewall
  networking.applicationFirewall = {
    enable = true;
    enableStealthMode = true;
  };

  system.defaults = {
    # Mouse settings
    ".GlobalPreferences" = {
      "com.apple.mouse.scaling" = 0.5;   # Lower speed (range: 0.0 to 3.0)
    };

    # Add newer mouse settings not yet supported by nix-darwin
    CustomUserPreferences = {
      ".GlobalPreferences" = {
        "com.apple.mouse.linear" = 1;    # Disable acceleration (Sonoma+)
      };
    };

    # login window settings
    loginwindow = {
      # disable guest account
      GuestEnabled = false;
      # show name instead of username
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

    # file viewer settings
    finder = {
      AppleShowAllExtensions = true;
      FXEnableExtensionChangeWarning = true;
      _FXShowPosixPathInTitle = true;
    };

    # trackpad settings
    trackpad = {
      # silent clicking = 0, default = 1
      ActuationStrength = 0;
      # enable tap-to-click
      Clicking = true;
      # enable tap-to-drag
      Dragging = true;
      # firmness level, 0 = lightest, 2 = heaviest
      FirstClickThreshold = 1;
      # firmness level for force touch
      SecondClickThreshold = 1;
      TrackpadRightClick = true;
      TrackpadCornerSecondaryClick = 0;
    };

    # dock settings
    dock = {
      # auto show and hide dock
      autohide = true;
      # remove delay for showing dock
      autohide-delay = 0.0;
      # how fast is the dock showing animation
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
