{ lib, pkgs, ... }:
let
  tmuxConf = lib.readFile ./default.conf;
in
{
  imports = [ ./claude-alert.nix ];

  programs.tmux = {
    enable = true;
    aggressiveResize = true;
    baseIndex = 1;
    terminal = "tmux-256color";
    keyMode = "vi";
    escapeTime = 0;
    historyLimit = 100000;
    focusEvents = true; # lets nvim's autoread notice files changed on disk
    shortcut = "a";

    extraConfig = tmuxConf;
    plugins = with pkgs.tmuxPlugins; [
      yank
      {
        plugin = dracula;
        # available plugins: battery, cpu-usage, git, gpu-usage, ram-usage, tmux-ram-usage, network, network-bandwidth, network-ping, ssh-session, attached-clients, network-vpn, weather, time, mpc, spotify-tui, kubernetes-context, synchronize-panes
        extraConfig = ''
          set -g @dracula-time-format "%d/%m/%Y %H:%M"
          set -g @dracula-plugins "time${lib.optionalString pkgs.stdenv.hostPlatform.isDarwin " battery"}"
          set -g @dracula-show-left-icon session

          # Looked up each time the bar is drawn, so changing the options recolours it.
          # Only the names the plugins above use.
          set -g @dracula-colors "white='#{@theme_fg}' gray='#{@theme_bar}' dark_gray='#{@theme_on_color}' dark_purple='#{@theme_active}' green='#{@theme_session}' yellow='#{@theme_prefix}' pink='#{@theme_info}'"

          # Catppuccin Mocha, until a theme is picked in nvim (<leader>fc), which writes
          # the file below: modules/home/nvim/lua/config/terminal-theme.lua
          set -g @theme_active '#495a80'
          set -g @theme_alert '#f38ba8'
          set -g @theme_alert_tint '#493446'
          set -g @theme_bar '#2c2d3e'
          set -g @theme_fg '#cdd6f4'
          set -g @theme_info '#89b4fa'
          set -g @theme_on_alert '#1e1e2e'
          set -g @theme_on_color '#1e1e2e'
          set -g @theme_prefix '#f9e2af'
          set -g @theme_session '#a6e3a1'
          source-file -q ~/.local/state/nvim/theme.tmux
        '';
      }
      {
        plugin = resurrect;
        extraConfig = "set -g @resurrect-strategy-nvim 'session'";
      }
      {
        plugin = continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
          set -g @continuum-save-interval '60' # minutes
        '';
      }
    ];
  };
}
