{ sloth, bindHomeDir, ... }:
{ pkgs-latest, ... }:

let
  name = "FireFox";
  pkgs = pkgs-latest {};

  arkenfox-ff = (pkgs.callPackage ../arkenfox-user.js.nix {
    patchSet = "FireFox";
  });
in
{
  nixpak."${name}" = {
    wrapper.packages = [
      { package = pkgs.firefox; binName = "firefox"; appFile = [
        { dropWMClass = true; }
      ];}
    ];

    dbus.policies = {
      "org.mozilla.firefox.*" = "own";
    };

    bubblewrap = {
      bind.ro = [
        [
          # mozilla.cfg
          ("${pkgs.firefox}/lib/firefox")
          ("/app/etc/firefox")
        ]
        [
          "${arkenfox-ff}"
          (sloth.concat' sloth.homeDir "/.mozilla/user.js")
        ]
      ];
      bind.rw = [
        (bindHomeDir name "/.mozilla")
        (sloth.mkdir (sloth.concat' sloth.homeDir "/Downloads/STG-backups"))
      ];
      network = true;
    };
  };
}
