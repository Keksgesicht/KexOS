{ config, username, ... }:

let
  hn = config.networking.hostName;

  srvCfg = {
    overrideStrategy = "asDropin";
  };
  srvCfgXDG = srvCfg // {
    preStart = "sleep 5s";
    after = [
      "xdg-document-portal.service"
    ];
  };
in
{
  # starting too early will sync excluded directories
  systemd.user.services = {
    "app-com.github.hluk.copyq@autostart" = srvCfgXDG;
    "app-com.nextcloud.desktopclient.nextcloud@autostart" = srvCfg // {
      preStart = "sleep 42s";
      after = [
        "home-${username}-Documents.mount"
        "home-${username}-Music.mount"
        "home-${username}-Pictures.mount"
      ];
    };
  } // (if (hn == "cookieclicker") then {
    "app-ferdium@autostart" = srvCfgXDG;
    "app-thunderbird@autostart" = srvCfgXDG;
    "app-WebViewer@autostart" = srvCfgXDG;
  } else {});
}
