{ config, username, home-dir, ... }:

{
  imports = [
    ./autostart-systemd-override.nix
  ];

  home-manager = {
    users."${username}" = {
      imports = [
        ((import ./applications.desktop.nix) config username)
        ((import ./autostart.nix) config username)
        ((import ./dconf.nix) home-dir)
        ./mimeapps.nix
      ];
    };
  };
}
