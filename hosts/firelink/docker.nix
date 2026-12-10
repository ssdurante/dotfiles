{ ... }:

{
  # Docker daemon with the compose and buildx plugins (`docker compose`).
  # samuel is in the docker group, so no sudo; that group is root-equivalent.
  virtualisation.docker = {
    enable = true;
    # Weekly `docker system prune` keeps old images and build cache from
    # piling up on the btrfs root.
    autoPrune.enable = true;
  };

  users.users.samuel.extraGroups = [ "docker" ];
}
