{...}: {
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = ["config.d/*"];
    settings = {
      "*" = {
        ForwardAgent = true;
      };
      "ssh.github.com" = {
        HostName = "ssh.github.com";
        User = "git";
        Port = 443;
      };
    };
  };
}
