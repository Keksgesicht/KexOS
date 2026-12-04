{ pkgs, pkgs-latest, username, ... }:

# https://nixos.wiki/wiki/Scanners
let
  pkgs-scan = pkgs-latest {
    config = {
      allowUnfree = true;
      problems.handlers."gtk+".broken = "ignore";
    };
  };
in
{
  hardware.sane = {
    enable = true;
    extraBackends = [
      pkgs-scan.epkowa
    ];
  };

  users.users."${username}" = {
    packages = [ pkgs.simple-scan ];
    extraGroups = [ "scanner" "lp" ];
  };

  environment.etc."sane.d/epson-gt-x750.conf".text = ''
    usb 0x04b8 0x0119
  '';
}
