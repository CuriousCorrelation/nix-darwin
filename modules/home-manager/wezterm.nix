{inputs, pkgs, ...}: let
  tabBar = {background, foreground, inactiveBackground, inactiveForeground, hoverBackground}: {
    inactive_tab_edge = hoverBackground;
    active_tab = {bg_color = background; fg_color = foreground;};
    inactive_tab = {bg_color = inactiveBackground; fg_color = inactiveForeground;};
    inactive_tab_hover = {bg_color = hoverBackground; fg_color = foreground;};
    new_tab = {bg_color = inactiveBackground; fg_color = inactiveForeground;};
    new_tab_hover = {bg_color = hoverBackground; fg_color = foreground;};
  };
  # Doom Themes' truecolor faces, at the version Doom's `:ui doom` module uses
  doomOne = rec {
    ansi = [
      "#282c34"
      "#ff6c6b"
      "#98be65"
      "#ecbe7b"
      "#51afef"
      "#c678dd"
      "#46d9ff"
      "#bbc2cf"
    ];
    brights = [
      "#73797e"
      "#ff8281"
      "#a7c77c"
      "#eec78e"
      "#6bbbf1"
      "#ce8ce2"
      "#61deff"
      "#dfdfdf"
    ];
    background = "#282c34";
    foreground = "#bbc2cf";
    selection_bg = "#42444a";
    cursor_bg = "#51afef";
    selection_fg = "none";
    cursor_fg = background;
    cursor_border = cursor_bg;
    tab_bar = tabBar {
      background = "#1d2026";
      inherit foreground;
      inactiveBackground = "#21242b";
      inactiveForeground = "#5b6268";
      hoverBackground = selection_bg;
    };
  };
  doomOneLight = rec {
    ansi = [
      "#fafafa"
      "#e45649"
      "#50a14f"
      "#986801"
      "#4078f2"
      "#a626a4"
      "#0184bc"
      "#383a42"
    ];
    brights = [
      "#9ca0a4"
      "#e86f64"
      "#6aaf69"
      "#a77e27"
      "#5c8cf3"
      "#b346b1"
      "#2796c6"
      "#1b2229"
    ];
    background = "#fafafa";
    foreground = "#383a42";
    selection_bg = "#d8d8d8";
    cursor_bg = "#4078f2";
    selection_fg = "none";
    cursor_fg = background;
    cursor_border = cursor_bg;
    tab_bar = tabBar {
      background = "#e7e7e7";
      inherit foreground;
      inactiveBackground = "#e1e1e1";
      inactiveForeground = "#a190a7";
      hoverBackground = selection_bg;
    };
  };
  fontFamily = "Iosevka Nerd Font Mono";
in {
  programs.wezterm = {
    package = inputs.app-nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.wezterm;
    enable = true;
    colorSchemes = {
      doom-one = doomOne;
      doom-one-light = doomOneLight;
    };
    extraConfig = ''
      local config = {}

      if wezterm.config_builder then
        config = wezterm.config_builder()
      end

      -- WebGpu avoids a rendering bug.
      config.front_end = "WebGpu"

      config.font = wezterm.font("${fontFamily}", { weight = 800 })
      config.font_size = 12
      config.set_environment_variables = { COLORTERM = "truecolor" }
      -- wezterm.gui is nil before the GUI starts
      local ok, appearance = wezterm.run_child_process {
        "/usr/bin/defaults", "read", "-g", "AppleInterfaceStyle",
      }
      local dark = ok and appearance:match("^Dark%s*$")
      local background = dark and "${doomOne.background}" or "${doomOneLight.background}"
      config.color_scheme = dark and "doom-one" or "doom-one-light"
      config.window_frame = {
        font_size = 12,
        active_titlebar_bg = background,
        inactive_titlebar_bg = background,
      }

      local act = wezterm.action
      config.disable_default_key_bindings = true
      config.keys = {
        { mods = "CMD", key = "1", action = act.ActivateTab(0) },
        { mods = "CMD", key = "2", action = act.ActivateTab(1) },
        { mods = "CMD", key = "3", action = act.ActivateTab(2) },
        { mods = "CMD", key = "4", action = act.ActivateTab(3) },
        { mods = "CMD", key = "5", action = act.ActivateTab(4) },
        { mods = "CMD", key = "6", action = act.ActivateTab(5) },
        { mods = "CMD", key = "7", action = act.ActivateTab(6) },
        { mods = "CMD", key = "8", action = act.ActivateTab(7) },
        { mods = "CMD", key = "9", action = act.ActivateTab(8) },
        { mods = "CMD", key = "0", action = act.ActivateTab(9) },
        { mods = "CMD|SHIFT", key = "LeftArrow", action = act.ActivateTabRelative(-1) },
        { mods = "CMD|SHIFT", key = "RightArrow", action = act.ActivateTabRelative(1) },
        { mods = "CMD|SHIFT", key = "q", action = act.CloseCurrentTab { confirm = true } },

        { mods = "CMD|SHIFT", key = "v", action = act.SplitVertical { domain = "CurrentPaneDomain" } },
        { mods = "CMD|SHIFT", key = "h", action = act.SplitHorizontal { domain = "CurrentPaneDomain" } },
        { mods = "CMD", key = "LeftArrow", action = act.ActivatePaneDirection("Left") },
        { mods = "CMD", key = "RightArrow", action = act.ActivatePaneDirection("Right") },
        { mods = "CMD", key = "UpArrow", action = act.ActivatePaneDirection("Up") },
        { mods = "CMD", key = "DownArrow", action = act.ActivatePaneDirection("Down") },
        { mods = "CMD|SHIFT", key = "w", action = act.CloseCurrentPane { confirm = false } },

        { mods = "CMD", key = "c", action = act.CopyTo("Clipboard") },
        { mods = "CMD", key = "v", action = act.PasteFrom("Clipboard") },
        { mods = "CMD", key = "-", action = act.DecreaseFontSize },
        { mods = "CMD", key = "=", action = act.IncreaseFontSize },
        { mods = "CMD|OPT", key = "k", action = act.ActivateCommandPalette },
        { mods = "CMD|OPT", key = "f", action = act.Search { CaseSensitiveString = ""} },
        { mods = "CMD", key = "t", action = act.SpawnTab("CurrentPaneDomain") },

        { mods = "CMD|SHIFT", key = "l", action = act.ShowDebugOverlay },
      }
      return config
    '';
  };
}
