{...}: let
  adventure = {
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
    selection_fg = "#feffff";
  };
  adventure_light = {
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
    selection_fg = "#feffff";
  };
  fontFamily = "Iosevka Nerd Font Mono";
in {
  programs.wezterm = {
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
      config.window_frame = {
        font_size = 12,
        active_titlebar_bg = "#feffff",
        inactive_titlebar_bg = "#feffff",
      }
      config.colors = {
        tab_bar = {
          inactive_tab_edge = "#dbded8",
          active_tab = { bg_color = "#feffff", fg_color = "#2b2b2b" },
          inactive_tab = { bg_color = "#e4d5c7", fg_color = "#685656" },
          inactive_tab_hover = { bg_color = "#dbded8", fg_color = "#2b2b2b" },
          new_tab = { bg_color = "#e4d5c7", fg_color = "#685656" },
          new_tab_hover = { bg_color = "#dbded8", fg_color = "#2b2b2b" },
        },
      }
      config.color_scheme = 'adventure_light'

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
