{
  config,
  pkgs,
  inputs,
  ...
}:
{
  # Plain nixpkgs waybar: comes from the binary cache, never compiles.
  # (The old overrideAttrs with -Dexperimental forced a source build and was
  # only needed for the long-gone wlr/workspaces module.)
  programs.waybar.enable = true;
  home.file = {
    ".config/waybar/config.jsonc".source = ./config.jsonc;
    ".config/waybar/style.css".source = ./style.css;
  };
}
