{ config, pkgs, username, ... }:

let
  uid = builtins.toString config.users.users."${username}".uid;
  sysd = "${pkgs.systemd}/bin/systemctl --no-block";
in
{
  imports = [
    ../common/usb-docking-station.nix
  ];

  services.udev.usbRule = {
    # disable USB ethernet adapter
    "99-usb-docking-disable-ethernet" = {
      vendor = "0b95";
      product = "1790";
      cmd = "ATTR{authorized}=\"0\"";
    };
  };

  powerManagement.asyncResumeCommands = [ ''
    ${sysd} restart kscreen-resume-wrapper.service
  '' ];

  systemd.services = {
    "kscreen-resume-wrapper" = {
      serviceConfig.User = username;
      environment.XDG_RUNTIME_DIR = "/run/user/${uid}";
      script = ''
        ${sysd} --user restart kscreen-resume.service
      '';
    };
  };

  systemd.user.services = {
    "kscreen-resume" = {
      path = with pkgs; [ coreutils kdePackages.libkscreen ];
      script = ''
        sleep 3s
        kscreen-doctor --dpms off || true
        sleep 2s
        kscreen-doctor --dpms on
      '';
    };
  };
}
