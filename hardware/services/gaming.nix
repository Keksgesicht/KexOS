{ pkgs, lib, username, ... }:

{
  powerManagement.cpuFreqGovernor = lib.mkForce "ondemand";

  users.users."${username}".packages = [
    # The Kone [+] shares its shell with the Kone XTD, so reuse that drawing.
    (pkgs.piper.overridePythonAttrs (prev: {
      patches = (prev.patches or [ ]) ++ [
        ./roccat-kone-plus_piper.patch
      ];
    }))
    # Keyboard (SKILLER SGK5: sudo skiller-ctl -h)
    # https://github.com/anyc/skiller-ctl
    (pkgs.callPackage ../../files/packages/skiller-ctl {})
  ];

  services.ratbagd = {
    enable = true;
    # Roccat Kone [+] (1e7d:2d51)
    # The Kone[+] uses the same HID protocol as the Kone XTD
    # (settings 0x2b, buttons 0x4d, macro 0x822 bytes; cf. hid-roccat-koneplus),
    # so it is handled by the generic "roccat" driver with Kone[+] DPI encoding
    # (100 DPI steps, up to 6000 DPI instead of 50 DPI steps, 200-8200 DPI).
    # The patch also reads the key mapping before decoding the buttons,
    # otherwise piper shows no button assignments.
    package = pkgs.libratbag.overrideAttrs (prev: {
      patches = (prev.patches or [ ]) ++ [
        ./roccat-kone-plus_libratbag.patch
      ];
    });
  };
}
