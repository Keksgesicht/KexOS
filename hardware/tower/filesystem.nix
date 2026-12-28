{ lib, ssd-mnt, ssd-name, hdd-mnt, hdd-name, nvm-mnt, nvm-name, ... }:

let
  ssd-numbers = [ 1 2 ];
  ssd-label   = "/dev/disk/by-label/${ssd-name}";

  hdd-numbers = [ 1 3 4 ];
  hdd-label   = "/dev/disk/by-label/${hdd-name}";

  nvm-numbers = [ 1 3 4 5 ];
  nvm-label   = "/dev/disk/by-label/${nvm-name}";

  list2luksdev = builtins.listToAttrs (map (num:
    let
      n = toString num;
    in
    {
      name = "main${n}";
      value = {
        device = "${ssd-label}${n}";
        crypttabExtraOpts = [ "tpm2-device=auto" ];
        bypassWorkqueues = true;
      };
    }
  ) ssd-numbers);

  inherit (lib.lists) forEach;
  list2crypttab = (name: label: numbers: opts: forEach numbers (num:
    let
      n = toString num;
    in
    "${name}${n}  ${label}${n}  -  ${opts}"
  ));

  noWorkqueues = "no-read-workqueue,no-write-workqueue";

  # https://www.freedesktop.org/software/systemd/man/latest/crypttab.html
  # nofail -> no Before=cryptsetup.target
  str4crypttab = builtins.concatStringsSep "\n" (
    (
      list2crypttab
      hdd-name hdd-label hdd-numbers
      "nofail,tpm2-device=auto"
    ) ++ [ "" ] ++ (
      list2crypttab
      nvm-name nvm-label nvm-numbers
      "nofail,tpm2-device=auto,discard,${noWorkqueues}"
    )
  );

  bfs-opts = [ "compress=zstd:3" ];
  crypt-req = (disk: numbers: lib.lists.forEach numbers (num:
    let
      n = toString num;
    in
    "x-systemd.requires=systemd-cryptsetup@${disk}${n}.service"
  ));
in
{
  boot.initrd.luks.devices = list2luksdev;
  environment.etc."crypttab".text = str4crypttab;

  # https://www.freedesktop.org/software/systemd/man/latest/systemd-fstab-generator.html
  fileSystems = {
    "/boot".device = "/dev/disk/by-uuid/AD3C-E855"; # see boot-backup.nix
    "${ssd-mnt}".device = lib.mkForce ssd-label;

    "${hdd-mnt}" = {
      device = lib.mkForce hdd-label;
      options = lib.mkForce ([
        "compress-force=zstd:3"
        "subvol=/"
        "nofail" # no Before=local-fs.target
      ] ++ crypt-req hdd-name hdd-numbers);
    };
    "${nvm-mnt}" = {
      device = nvm-label;
      fsType = "btrfs";
      options = bfs-opts ++ [
        "subvol=/"
        "nofail" # no Before=local-fs.target
      ] ++ crypt-req nvm-name nvm-numbers;
    };
  };
}
