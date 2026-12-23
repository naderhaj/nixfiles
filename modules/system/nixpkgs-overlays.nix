{ inputs, ... }:
{
  # `pkgs.unstable.<name>` — newer versions from nixos-unstable, available
  # alongside the stable package set. Use at call sites that need a fresher
  # version than the main nixpkgs pin provides.
  nixpkgs.overlays = [
    (final: prev: {
      unstable = import inputs.nixpkgs-unstable {
        inherit (prev.stdenv.hostPlatform) system;
        config.allowUnfree = true;
      };

      # Home Manager wraps programs.neovim.package with this. It must come from
      # the same nixpkgs as neovim (unstable, see modules/home/nvim/nvim.nix):
      # on Linux it rewrites nvim's .desktop file, which 0.13 renamed.
      wrapNeovimUnstable = final.unstable.wrapNeovimUnstable;
    })
  ];
}
