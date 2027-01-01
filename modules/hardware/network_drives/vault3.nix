{ ... }:
{
  boot.supportedFilesystems = [ "fuse.sshfs" ];
  
  # Required because you are using the "allow_other" mount option
  programs.fuse.userAllowOther = true;

  fileSystems."/mnt/vault3" = {
    device = "ryan@192.168.1.67:/mnt/vault3";
    fsType = "fuse.sshfs";
    options = [
      "nodev"
      "noatime"
      "allow_other"
      "_netdev"
      "x-systemd.automount"
      "noauto"
      "nofail"

      # Authentication & Host Key Verification for root/systemd
      "IdentityFile=/home/ryan/.ssh/id_ed25519"
      "UserKnownHostsFile=/home/ryan/.ssh/known_hosts"
      "StrictHostKeyChecking=accept-new"

      # Ownership & Stability
      "idmap=user"
      "uid=1000"
      "gid=100"
      "reconnect"
      "ServerAliveInterval=15"
      "ServerAliveCountMax=3"
    ];
  };
}
