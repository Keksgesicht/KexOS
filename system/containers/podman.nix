{ self, pkgs-fetch, lib, username, ...}:

let
  pkgs = (pkgs-fetch
    "d4f25a3e562008648d45bcf2d70bcc7422cad84e"
    "sha256-x9sADJvoVG0L6RejZB+/BB4YiGZFBZrfTlhF4uBq1tQ="
    {}
  );
in
{
  virtualisation = {
    podman = {
      enable = true;
      package = pkgs.podman;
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
}
