{
  virtualisation.oci-containers.containers."jellyfin" = {
    autoStart = true;
    image = "jellyfin/jellyfin";
    user = "1000:1000";
    extraOptions = [
      "--network=host"
      "--device=/dev/dri:/dev/dri"
      "--group-add=303"
      "--group-add=26"
    ];
    volumes = [
      "/mnt/vault3/@data/jellyfin/config:/config"
      "/mnt/vault3/@data/jellyfin/cache:/cache"
      "/mnt/vault3/@data:/mnt/vault3"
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
