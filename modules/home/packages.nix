{ pkgs, lib, ... }:
{
  home.packages = [
    pkgs.man-pages # linux programmer's manual
    pkgs.zip # archives
    pkgs.unzip # archives
    pkgs.docker
    pkgs.docker-compose # docker manager
    pkgs.fastfetch # command-line system information
    pkgs.tree # display files in a tree view
    pkgs.tree-sitter # syntax highlighting
    pkgs.fd # a better `find`
    pkgs.file # file type
    pkgs.xxd # hexdump
    pkgs.nmap # network scanner
    pkgs.duf # disk usage
    pkgs.dust # disk usage tree
    pkgs.sd # simpler find & replace
    pkgs.nixfmt # official nix formatter (RFC 166 style, used by nixpkgs)
    pkgs.lua-language-server
    pkgs.lua
    pkgs.go
    pkgs.python3
    pkgs.jdk # Java Development Kit
    pkgs.gcc14
    pkgs.cargo
    pkgs.rustc
    pkgs.rustfmt # `cargo fmt`; also nvim's Rust format-on-save, via rust-analyzer
    pkgs.clippy # `cargo clippy`; rustaceanvim lints with it when it's on PATH
    pkgs.cargo-nextest # test runner; rustaceanvim uses it when it's on PATH
    pkgs.inetutils # provides `ftp`, `telnet`, ...
    pkgs.dig # DNS lookup
    pkgs.openresolv # DNS resolver
    pkgs.unstable.claude-code
    pkgs.nodejs_24
    pkgs.gh
    pkgs.unstable.opencode
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
    pkgs.coreutils # provides `dd` with --status=progress
    pkgs.colima # docker daemon (lightweight VM), lower battery use than Docker Desktop
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.gdb # gdb doesn't build on macOS, only install on Linux
    pkgs.iputils # provides `ping`, `ifconfig`, ...
    pkgs.libuuid # `uuidgen` (already pre-installed on mac)
    pkgs.font-awesome # awesome fonts
    pkgs.material-design-icons # fonts with glyphs
    pkgs.vscode
  ];

  # rustc targets macOS 11 by default, but nixpkgs builds Rust's std for a newer
  # version, so every link warns "built for newer macOS version". An already-set
  # MACOSX_DEPLOYMENT_TARGET (e.g. from a dev shell) still wins.
  programs.cargo = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = true;
    package = null; # installed above
    settings.env.MACOSX_DEPLOYMENT_TARGET = pkgs.stdenv.hostPlatform.darwinMinVersion;
  };
}
