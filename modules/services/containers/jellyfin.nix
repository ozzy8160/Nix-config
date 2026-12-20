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

      # Movies subfolders mapped 1:1 to /mnt/vault3/<name>
      "/mnt/vault3/@data/movies/Action:/mnt/vault3/Action"
      "/mnt/vault3/@data/movies/Chick flicks:/mnt/vault3/Chick flicks"
      "/mnt/vault3/@data/movies/Christmas:/mnt/vault3/Christmas"
      "/mnt/vault3/@data/movies/Comedy:/mnt/vault3/Comedy"
      "/mnt/vault3/@data/movies/DBZ:/mnt/vault3/DBZ"
      "/mnt/vault3/@data/movies/DC:/mnt/vault3/DC"
      "/mnt/vault3/@data/movies/Documentaries:/mnt/vault3/Documentaries"
      "/mnt/vault3/@data/movies/Drama:/mnt/vault3/Drama"
      "/mnt/vault3/@data/movies/guitar lessons:/mnt/vault3/guitar lessons"
      "/mnt/vault3/@data/movies/Horror:/mnt/vault3/Horror"
      "/mnt/vault3/@data/movies/kids movies:/mnt/vault3/kids movies"
      "/mnt/vault3/@data/movies/Scifi:/mnt/vault3/scifi"
      "/mnt/vault3/@data/movies/starwars movies:/mnt/vault3/starwars movies"
      "/mnt/vault3/@data/movies/Super Hero:/mnt/vault3/Super Hero"
      "/mnt/vault3/@data/movies/unseen movies:/mnt/vault3/unseen movies"

      # Shows subfolders mapped 1:1 to /mnt/vault3/<name>
      "/mnt/vault3/@data/shows/Old Tv:/mnt/vault3/old tv"
      "/mnt/vault3/@data/shows/starwars tv:/mnt/vault3/starwars tv"
      "/mnt/vault3/@data/shows/tv:/mnt/vault3/tv"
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
