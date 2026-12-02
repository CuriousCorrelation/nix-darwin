{inputs, pkgs, ...}: let
  tabBar = {background, foreground, inactiveBackground, inactiveForeground, hoverBackground}: {
    inactive_tab_edge = hoverBackground;
    active_tab = {bg_color = background; fg_color = foreground;};
    inactive_tab = {bg_color = inactiveBackground; fg_color = inactiveForeground;};
    inactive_tab_hover = {bg_color = hoverBackground; fg_color = foreground;};
    new_tab = {bg_color = inactiveBackground; fg_color = inactiveForeground;};
    new_tab_hover = {bg_color = hoverBackground; fg_color = foreground;};
  };
  adventure = rec {
    ansi = [
      "#040404"
      "#d84a33"
      "#5da602"
      "#eebb6e"
      "#417ab3"
      "#e5c499"
      "#bdcfe5"
      "#dbded8"
    ];
    brights = [
      "#685656"
      "#d76b42"
      "#99b52c"
      "#ffb670"
      "#97d7ef"
      "#aa7900"
      "#bdcfe5"
      "#e4d5c7"
    ];
    background = "#2b2b2b";
    foreground = "#feffff";
    selection_bg = "#417ab3";
    selection_fg = foreground;
    cursor_bg = foreground;
    cursor_fg = background;
    cursor_border = foreground;
    tab_bar = tabBar {
      inherit background foreground;
      inactiveBackground = builtins.elemAt ansi 0;
      inactiveForeground = builtins.elemAt ansi 7;
      hoverBackground = builtins.elemAt brights 0;
    };
  };
  adventure_light = rec {
    ansi = [
      "#685656"
      "#d84a33"
      "#5da602"
      "#eebb6e"
      "#417ab3"
      "#e5c499"
      "#bdcfe5"
      "#2b2b2b"
    ];
    brights = [
      "#685656"
      "#d76b42"
      "#99b52c"
      "#ffb670"
      "#97d7ef"
      "#aa7900"
      "#bdcfe5"
      "#2b2b2b"
    ];
    background = "#feffff";
    foreground = "#2b2b2b";
    selection_bg = "#417ab3";
    selection_fg = background;
    cursor_bg = foreground;
    cursor_fg = background;
    cursor_border = foreground;
    tab_bar = tabBar {
      inherit background foreground;
      inactiveBackground = "#e4d5c7";
      inactiveForeground = builtins.elemAt ansi 0;
      hoverBackground = "#dbded8";
    };
  };
  fontFamily = "Iosevka Nerd Font Mono";
in {
  programs.wezterm = {
    package = inputs.app-nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.wezterm;
    enable = true;
    colorSchemes = {
      adventure = adventure;
      adventure_light = adventure_light;
    };
    extraConfig = ''
      -- This table will hold the configuration.
      local config = {}

      -- In newer versions of wezterm, use the config_builder which will
      -- help provide clearer error messages
      if wezterm.config_builder then
        config = wezterm.config_builder()
      end

      -- workaround rendering bug
      config.front_end = "WebGpu"

      config.font = wezterm.font("${fontFamily}", { weight = 800 })
      config.font_size = 12
      config.set_environment_variables = { COLORTERM = "truecolor" }
      local appearance = wezterm.gui and wezterm.gui.get_appearance() or "Light"
      local dark = appearance:find("Dark", 1, true)
      local background = dark and "${adventure.background}" or "${adventure_light.background}"
      config.color_scheme = dark and "adventure" or "adventure_light"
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
