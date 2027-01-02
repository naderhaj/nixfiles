{ config, pkgs, ... }:
{
  # Enable niri (scrollable-tiling Wayland compositor).
  # The nixpkgs module also wires up screen sharing (xdg-desktop-portal-gnome),
  # gnome-keyring and the session file — everything comes from the binary cache.
  programs.niri.enable = true;

  # Bluetooth support
  services.blueman.enable = true;
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # greetd: autologin into niri on boot, tuigreet after a logout
  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "niri-session";
        user = "zeus";
      };
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri-session";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    # Clipboard
    wl-clipboard         # wl-copy / wl-paste
    wl-clip-persist      # keep clipboard content after the source app closes
    cliphist             # clipboard history, picked via rofi (Ctrl+Alt+V)

    # Audio/Media control
    pavucontrol
    playerctl

    # Screen lock and wallpaper
    swaylock
    swaybg

    # X11 apps under niri (niri auto-spawns it when present in PATH)
    xwayland-satellite

    # Polkit agent for authentication dialogs
    polkit_gnome
  ];

  # PAM service for hyprlock — without this the lock screen cannot
  # authenticate and would never unlock
  security.pam.services.hyprlock = { };

  # Enable polkit
  security.polkit.enable = true;
  # Expose polkit_gnome's agent at /run/current-system/sw/libexec so the
  # niri config can spawn it by a stable path
  environment.pathsToLink = [ "/libexec" ];

  # Auto-mount USB drives (also needed by thunar)
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # Fonts for waybar/notification icons
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    font-awesome
    material-design-icons
  ];

  # Enable dconf for GTK applications
  programs.dconf.enable = true;

  environment.sessionVariables = {
    # Hint electron apps to use Wayland
    NIXOS_OZONE_WL = "1";

    # Firefox Wayland
    MOZ_ENABLE_WAYLAND = "1";
  };
}
