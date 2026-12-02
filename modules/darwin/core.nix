{
  inputs,
  config,
  ...
}: {
  system.primaryUser = config.user.name;

  environment = {
    etc = {
      darwin.source = "${inputs.darwin}";
    };
  };

  nix = {
    nixPath = [
      "darwin=/etc/${config.environment.etc.darwin.target}"
    ];
    extraOptions = ''
      extra-platforms = x86_64-darwin aarch64-darwin
    '';
  };

  imports = [
    ./aqua.nix
  ];

  security.pam.services.sudo_local.touchIdAuth = true;

  system.stateVersion = 6;
}
