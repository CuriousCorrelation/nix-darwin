{inputs, ...}: {
  hm.imports = [
    ../home-manager
    inputs.nix-index-database.homeModules.nix-index
  ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
  };
}
