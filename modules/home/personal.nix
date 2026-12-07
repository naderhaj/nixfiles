{ inputs, pkgs, ... }:

{
  # OpenSSH reads this; HM never touches it
  programs.ssh.includes = [ "~/.ssh/config.local" ];

  programs.ssh.settings."*" = {
    ServerAliveInterval = 30;
    ServerAliveCountMax = 3;
  };

  home.packages = with pkgs; [
    unstable.postgresql
    unstable.k9s
    unstable.kubernetes-helm
  ];

}
