# On the British layout Shift+3 types £ and Option+3 types #, so the rule
# swaps Shift+3 for Option+3 under that layout only. Karabiner rewrites
# its own file from the settings window, so `force` replaces it here.
{...}: {
  xdg.configFile."karabiner/karabiner.json" = {
    force = true;
    text = builtins.toJSON {
      profiles = [
        {
          name = "Default";
          selected = true;
          virtual_hid_keyboard.keyboard_type_v2 = "iso";
          complex_modifications.rules = [
            {
              description = "British: Shift+3 types #";
              manipulators = [
                {
                  type = "basic";
                  from = {
                    key_code = "3";
                    modifiers = {
                      mandatory = ["shift"];
                      optional = ["caps_lock"];
                    };
                  };
                  to = [
                    {
                      key_code = "3";
                      modifiers = ["left_option"];
                    }
                  ];
                  conditions = [
                    {
                      type = "input_source_if";
                      input_sources = [{input_source_id = "^com\\.apple\\.keylayout\\.British$";}];
                    }
                  ];
                }
              ];
            }
          ];
        }
      ];
    };
  };
}
