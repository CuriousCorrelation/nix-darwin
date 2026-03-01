{...}: {
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = ["config.d/*"];
    matchBlocks = {
      "*" = {
        forwardAgent = true;
      };
      "ssh.github.com" = {
        hostname = "ssh.github.com";
        user = "git";
        port = 443;
      };
    };
  };
}
