{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/system/common-packages.nix
    ../../modules/system/common-linux-packages.nix
    ../../modules/system/nixpkgs-overlays.nix
    ../../modules/system/fonts.nix
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # ssd
  services.fstrim.enable = true;

  networking.hostName = "zeus";

  # Enable networking
  networking.networkmanager.enable = true;

  # Remote access: Tailscale, with SSH reachable only over the tailnet.
  # After the first switch, log in once with `sudo tailscale up`.
  services.tailscale = {
    enable = true;
    openFirewall = true; # UDP 41641, lets peers connect directly instead of through relays
  };

  services.openssh = {
    enable = true;
    openFirewall = false; # port 22 is opened on tailscale0 only, below
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "zeus" ];
    };
  };
  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22 ];

  # Direct cable to node01 on eno1. node01 sends the Wake-on-LAN packet over it,
  # which needs no IP address (IPv4 on this cable once broke node01's k3s). IPv6
  # link-local only, with a fixed address derived from the MAC, as a backup SSH path:
  #   ssh -J node01 'zeus@[fe80::7656:3cff:fe65:2858%eth0]'
  networking.networkmanager.ensureProfiles.profiles.node01-link = {
    connection = {
      id = "node01-link";
      type = "ethernet";
      interface-name = "eno1";
    };
    ipv4.method = "disabled";
    ipv6 = {
      method = "link-local";
      addr-gen-mode = "eui64";
    };
  };
  networking.firewall.interfaces.eno1.allowedTCPPorts = [ 22 ];

  # Arm Wake-on-LAN on eno1 at every boot. (networking.interfaces.<name>.wakeOnLan
  # matches the kernel's original name, eth0, so it would not apply to eno1.)
  systemd.services.wol-eno1 = {
    description = "Enable Wake-on-LAN on eno1";
    wantedBy = [ "multi-user.target" ];
    requires = [ "sys-subsystem-net-devices-eno1.device" ];
    after = [ "sys-subsystem-net-devices-eno1.device" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.ethtool}/bin/ethtool -s eno1 wol g";
    };
  };

  # zeus is reached remotely: never suspend or hibernate.
  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  # The firmware boots Windows by default (Windows Boot Manager first in the
  # boot order, set once with efibootmgr); systemd-boot's own default is NixOS.
  # Passwordless so the Mac can reboot (into Windows), power off, or pick NixOS next.
  security.sudo.extraRules = [
    {
      users = [ "zeus" ];
      commands = [
        {
          command = "/run/current-system/sw/bin/systemctl reboot";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/systemctl poweroff";
          options = [ "NOPASSWD" ];
        }
        {
          command = "/run/current-system/sw/bin/boot-nixos-next";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  # Set your time zone.
  time.timeZone = "Europe/Paris";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  users.users.zeus = {
    isNormalUser = true;
    description = "zeus";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
    ];
    # Only mbp2023's key: SSH into zeus works from that Mac alone.
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILwPunD2qMdKy+aP6y9JemWPujA9BdTi7ezA7l/6R3TT mbp2023"
    ];
    packages = with pkgs; [
      git
      xclip
    ];
  };

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;

  programs.firefox.enable = true;
  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  programs.thunar.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = [
    pkgs.kitty
    pkgs.playerctl
    pkgs.pamixer
    pkgs.pciutils
    pkgs.ghostty
    # Next boot or wake goes to systemd-boot (default NixOS) once, instead of Windows.
    (pkgs.writeShellApplication {
      name = "boot-nixos-next";
      runtimeInputs = [
        pkgs.efibootmgr
        pkgs.gawk
      ];
      text = ''
        num=$(efibootmgr | awk '/Linux Boot Manager/ && !found++ { print substr($1, 5, 4) }')
        if [ -z "$num" ]; then
          echo "boot-nixos-next: no 'Linux Boot Manager' entry in efibootmgr" >&2
          exit 1
        fi
        efibootmgr --bootnext "$num"
      '';
    })
  ];

  boot.initrd.kernelModules = [ "amdgpu" ];
  services.xserver.videoDrivers = [ "amdgpu" ];

  virtualisation = {
    docker = {
      enable = true;
      autoPrune = {
        enable = true;
        dates = "weekly";
      };
    };
  };

  nix = {

    settings = {
      auto-optimise-store = true;
      # When free space drops below 10 GiB during a build, collect garbage until 30 GiB is free
      min-free = 10 * 1024 * 1024 * 1024;
      max-free = 30 * 1024 * 1024 * 1024;
    };

    extraOptions = ''
      # needed for nix-direnv
      keep-outputs = true
      keep-derivations = true

      # assuming the builder has a faster internet connection
      builders-use-substitutes = true

      experimental-features = nix-command flakes
    '';

    # Perform garbage collection weekly to maintain low disk usage
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };

  };

  # Iosevka as the primary font everywhere.
  # Base font packages are installed by modules/system/fonts.nix; add the plain
  # Iosevka family (the shared module only ships the Nerd Font variant) and pin
  # the fontconfig defaults here.
  fonts = {
    packages = [ pkgs.iosevka ];
    fontconfig.defaultFonts = {
      monospace = [ "Iosevka Nerd Font" "Iosevka" ];
      sansSerif = [ "Iosevka" ];
      serif = [ "Iosevka" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Configure keymap in X11
  services.xserver = {
    xkb = {
      layout = "us";
      variant = "";
    };
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11"; # Did you read the comment?

}
