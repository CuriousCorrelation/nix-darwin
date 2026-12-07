{inputs, pkgs, ...}: {
  environment = {
    systemPackages = with pkgs; [
      coreutils-full
      findutils
      diffutils
      curl
      wget
      git
      jq

      bat
      fzf
      ripgrep
    ];
    etc = {
      home-manager.source = "${inputs.home-manager}";
      nixpkgs.source = "${inputs.nixpkgs}";
      stable.source = "${inputs.stable}";
    };
  };
}
