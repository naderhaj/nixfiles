{ lib, pkgs, ... }:
{
  home.sessionVariables = {
    DISPLAY = ":0";
    EDITOR = "nvim";
    TERMINAL = "ghostty";
  }
  # On macOS Firefox is a manually installed .app with no `firefox` on PATH;
  # leaving BROWSER unset makes gh & co. fall back to `open` (default browser).
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    BROWSER = "firefox";
  };

  home.shellAliases = {
    l = "eza -al";
    lsd = "eza --long --header --git --all";
    dps = "docker ps --all";
    stopanddeleteallcontainers = "docker stop $(docker ps -a -q) && docker rm $(docker ps -a -q)";
    deleteallvolumes = "docker volume rm $(docker volume ls -q)";
    zshreload = "source ~/.zshrc";
    zshrc = "nvim ~/projects/nixfiles/modules/home/zsh/default.nix";
    c = "clear";
    # git
    gs = "git status";
    gd = "git diff";
    gc = "git commit -v";
    # editor
    v = "nvim";
    installedpackages = "nix-store --query --requisites /run/current-system";
    installedpackagespretty = "nix-store --query --requisites /run/current-system | cut -d- -f2- | sort | uniq";
    # kubectl
    k = "kubectl";
  };
}
