{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [
    ./configuration.nix
    ./hardware-configuration.nix
    ../../modules/system/desktop-environments/niri.nix # Enable niri
    ../../modules/system/binary-caches.nix
  ];

  nix.settings = {
    trusted-users = [ "zeus" ];
  };

}
