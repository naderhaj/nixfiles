{ lib, pkgs, ... }: {
  # Niri configuration (KDL format)
  home.file = {
    ".config/niri/config.kdl".source = ./config.kdl;
    ".config/niri/wallpaper.png".source = ./wallpaper.png;
  };
}
