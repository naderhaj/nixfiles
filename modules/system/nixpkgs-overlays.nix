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

      # On Linux the wrapper rewrites nvim's .desktop file, which 0.13 renamed,
      # so it must match the nvim it wraps: Home Manager's is from unstable
      # (modules/home/nvim/nvim.nix), zeus's system-wide one is stable. Drop
      # this once the stable pin ships 0.13.
      wrapNeovimUnstable =
        nvim:
        (if prev.lib.versionAtLeast nvim.version "0.13" then final.unstable else prev).wrapNeovimUnstable
          nvim;
    })
  ];
}
