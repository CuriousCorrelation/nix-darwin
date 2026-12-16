# On the British layout Shift+3 types £ and Option+3 types #, so the rule
# swaps Shift+3 for Option+3 under that layout only. Karabiner refuses a
# read-only file, so each switch copies it in writable, not as a link.
# Right Option, as terminals read left Option as Meta and Emacs then gets M-3.
{
  config,
  lib,
  pkgs,
  ...
}: let
  karabinerJson = pkgs.writeText "karabiner.json" (builtins.toJSON {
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
                    modifiers = ["right_option"];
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
  });
  karabinerDir = "${config.xdg.configHome}/karabiner";
in {
  home.activation.karabiner = lib.hm.dag.entryAfter ["linkGeneration"] ''
    run mkdir -p ${lib.escapeShellArg karabinerDir}
    run rm -f ${lib.escapeShellArg "${karabinerDir}/karabiner.json"}
    run install -m 0644 ${karabinerJson} ${lib.escapeShellArg "${karabinerDir}/karabiner.json"}
  '';
}
