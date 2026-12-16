{ config, pkgs, ... }:
{
  virtualisation.oci-containers.containers = {
    navidrome = {
      image = "docker.io/deluan/navidrome:latest";
      ports = [ "4533:4533" ];
      user = "1000:1000";
      autoStart = true;
      volumes = [
        "/podman/navidrome/:/data"
        "/mnt/vault3/@data/music/:/music:ro"
      ];
      environment = {
        ND_SCANSHEDULE = "@every 15m";
        ND_LOGLEVEL = "info";
      };
    };
  };
}
