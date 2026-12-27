{ self, config, pkgs, lib, username, ...}:

let
  myConts = config.virtualisation.oci-containers.containers;
  conUnits = lib.mapAttrsToList (_: c: "${c.serviceName}.service") myConts;
in
{
  virtualisation = {
    podman = {
      enable = true;
      #package = pkgs.podman;
      #extraRuntimes = [ pkgs.runc ];

      # Create a `docker` alias for podman, to use it as a drop-in replacement
      dockerCompat = true;
      dockerSocket.enable = true;
    };

    containers = {
      enable = true;
      storage.rootful.settings = {
        storage = {
          driver = lib.mkForce "btrfs";
          graphroot = "/var/lib/containers/storage";
          runroot = "/run/containers/storage";
        };
      };
    };

    oci-containers.backend = "podman";
  };

  users.users."${username}".packages = with pkgs; [
    docker-compose
    podman-compose
  ];

  environment.etc = {
    "containers/networks/server.json" = {
      source = "${self}/files/linux-root/etc/containers/networks/server.json";
    };
  };

  # mount container storage before any container starts (see impermanence)
  fileSystems = lib.mkIf (myConts != {}) {
    "/var/lib/containers".options = lib.concatMap (unit: [
      "x-systemd.before=${unit}"
      "x-systemd.required-by=${unit}"
    ]) conUnits;
  };
}
