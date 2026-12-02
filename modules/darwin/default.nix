{inputs, lib, pkgs, ...}: let
  appPkgs = import inputs.app-nixpkgs {
    inherit (pkgs.stdenv.hostPlatform) system;
    config = import ../config.nix;
  };
  # The nixpkgs pin has an older ChatGPT.
  chatgptVersion = "26.1123.92249";
  chatgpt =
    if lib.versionOlder appPkgs.chatgpt.version chatgptVersion
    then appPkgs.chatgpt.overrideAttrs (old: {
      passthru = old.passthru // {
        source = {
          version = chatgptVersion;
          src = {
            url = "https://persistent.oaistatic.com/codex-app-prod/ChatGPT-darwin-arm64-${chatgptVersion}.zip";
            hash = "sha256-pn5XIrDsCmyOaVpPMdZXYdz2G0AJq/O6SAI7XQiTxHU=";
          };
        };
      };
    })
    else appPkgs.chatgpt;

  claude-desktop = appPkgs.stdenvNoCC.mkDerivation (finalAttrs: {
    pname = "claude-desktop";
    version = "18.19841.1";
    src = appPkgs.fetchurl {
      url = "https://downloads.claude.ai/releases/darwin/universal/${finalAttrs.version}/Claude-8de9990d09702d40816f7eba4cbf8cdb52d52f5b.zip";
      hash = "sha256-3TSUaM0XBcxz8045LLP5EudyPMGvcnhsW3flXEtL2W4=";
    };

    dontUnpack = true;
    dontFixup = true;
    installPhase = ''
      runHook preInstall
      mkdir -p "$out/Applications"
      /usr/bin/ditto -x -k "$src" "$out/Applications"
      test -x "$out/Applications/Claude.app/Contents/MacOS/Claude"
      runHook postInstall
    '';

    meta = {
      description = "Anthropic Claude desktop app";
      homepage = "https://claude.com/download";
      license = lib.licenses.unfree;
      platforms = lib.platforms.darwin;
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      mainDarwinApp = "Claude.app";
    };
  });

  # The nixpkgs pin has an older Slack.
  slackVersion = "4.53.292";
  slack = appPkgs.slack.overrideAttrs (old: lib.optionalAttrs (lib.versionOlder old.version slackVersion) {
    version = slackVersion;
    src = appPkgs.fetchurl {
      url = "https://downloads.slack-edge.com/desktop-releases/mac/arm64/${slackVersion}/Slack-${slackVersion}-macOS.dmg";
      hash = "sha256-s1iiDpM6iJ52+qRsWB49nFnwNt074WkutZPbkAZGAGo=";
    };
  });
in {
  imports = [
    ../common.nix
    ./core.nix
    ./brew.nix
    ./preferences.nix
  ];

  environment.systemPackages = [
    appPkgs.firefox-bin
    appPkgs.google-chrome
    chatgpt
    claude-desktop
    slack
  ];
}
