{
  virtualisation.oci-containers.containers."jellyfin" = {
    autoStart = true;
    image = "jellyfin/jellyfin";
    user = "1000:1000";
    volumes = [
      "/mnt/vault3/@data/jellyfin/config:/config"
      "/mnt/vault3/@data/jellyfin/cache:/cache"
      "/mnt/vault3/@data:/mnt/vault3"
    ];    ports = [
      "8096:8096"
      "8920:8920"
    ];
  };

  systemd.tmpfiles.rules = [
    "d /mnt/vault3/@data/jellyfin 0755 1000 1000 -"
    "d /mnt/vault3/@data/jellyfin/config 0755 1000 1000 -"
    "d /mnt/vault3/@data/jellyfin/cache 0755 1000 1000 -"
  ];

  systemd.services.podman-jellyfin.unitConfig.RequiresMountsFor = [ "/mnt/vault3" ];

  networking.firewall.allowedTCPPorts = [ 8096 ];
}
