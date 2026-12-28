{ config, pkgs, lib, ... }:

let
  tpmAcpiInitrd = pkgs.runCommand "acpi-tpm2-override.cpio" {
    # dump ACPI table and decompile
    # > sudo acpidump -b -t DSDT
    # > iasl -d dsdt.dat
    # replace `LTFB = 0x1000` with `LTFB = 0x4000` to fill hole
    src = ../../files/dsdt-tpm-fix.dsl;
    nativeBuildInputs = with pkgs; [
      acpica-tools
      cpio
    ];
  } ''
    mkdir -p kernel/firmware/acpi
    iasl -p "$PWD/DSDT" -sa "$src" 2>/dev/null
    cp DSDT.aml kernel/firmware/acpi/dsdt.aml
    find kernel | cpio -H newc --create > "$out"
  '';
in
{
  config = lib.mkMerge [
    # enable only for non-specialised boot entry
    (lib.mkIf (config.specialisation != {}) {
      # override ACPI tables
      boot.initrd.prepend = lib.mkBefore [ "${tpmAcpiInitrd}" ];

      # Linux marks NVS memory as busy, so tpm_crb can't claim it.
      # Memory marked "reserved" isn't busy, so convert just
      # those 32 KiB (type 4 is NVS, type 2 is reserved):
      boot.kernelParams = [
        "memmap=0x8000%0x78e37000-4+2"
      ];
    })

    # disable systemd unit to reduce boot time when TPM is not useable
    (lib.mkIf (config.specialisation == {}) {
      systemd.tpm2.enable = false;
      boot.initrd.systemd.tpm2.enable = lib.mkForce false;
    })
  ];
}
