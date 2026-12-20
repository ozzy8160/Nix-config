{ config, pkgs, inputs, ... }:
{
  imports =
    [
      ./hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Enable networking and set host name
  networking.networkmanager.enable = false;
  networking.hostName = "nixos-file-server"; # Define your hostname.

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.ryan = {
    isNormalUser = true;
    description = "ryan";
    extraGroups = [ "networkmanager" "wheel" "podman" ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILDarWWletcsNNavq9AQZr3I+3HE/6VaQlqPd0sdzSjG ryanpctech81@gmail.com" #GamingPC
    ];
  };
  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    nvtop
  ];
   programs.gnupg.agent = {
     enable = true;
     enableSSHSupport = true;
   };
  #  #jellyfin
  #  services.jellyfin = {
  #  enable = true;
  #  openFirewall = true;
  #  };
  # Enable the OpenSSH daemon.
    services.openssh = {
    enable = true;
    sftpServerExecutable = "internal-sftp";
    sftpFlags = [ "-d /mnt/vault3/@data" ];
    settings = {
      PasswordAuthentication = true;
      AllowUsers = null;
      Macs = [
        "hmac-sha2-512-etm@openssh.com"
        "hmac-sha2-256-etm@openssh.com"
        "umac-128-etm@openssh.com"
        "hmac-sha2-512"
        "hmac-sha2-256"
      ];
      KexAlgorithms = [
        "sntrup761x25519-sha512@openssh.com"
        "curve25519-sha256"
        "curve25519-sha256@libssh.org"
        "ecdh-sha2-nistp256"
        "ecdh-sha2-nistp384"
        "ecdh-sha2-nistp521"
        "diffie-hellman-group-exchange-sha256"
        "diffie-hellman-group14-sha256"
      ];
    };
  };




  services.tailscale.enable = true;

  networking.firewall = {
    trustedInterfaces = [ "tailscale0" ];
    allowedUDPPorts = [ config.services.tailscale.port ];
  };
  security.pam.services.vsftpd = {};
  services.dbus.implementation = "dbus";


  services.vsftpd = {
    enable = true;
    writeEnable = true;
    localUsers = true;
    localRoot="/mnt/vault3/@data";
    chrootlocalUser = true;
    allowWriteableChroot = true;
    userlistEnable = true;
    userlist = [ "ryan" ];
    # Optional FTPS (uncomment only if you generate /etc/ssl/vsftpd.pem and enable FTPS in your phone FTP app):
    # forceLocalDataSSL = true;
    # forceLocalLoginSSL = true;
    # rsaCertFile = "/etc/ssl/vsftpd.pem";
    extraConfig = ''
      local_umask=002
      file_open_mode=0664
      pasv_enable=YES
      pasv_min_port=56250
      pasv_max_port=56260
    '';
  };  # services.vsftpd = {
  # enable = true;
  # writeEnable = true;
  # localUsers = true;
  # extraConfig = ''
  #   local_umask=002
  #   file_open_mode=0664
  # '';
  #};
  # Open ports in the firewall.
  networking.firewall = {
    allowedTCPPorts = [ 21 22 80 81 443 8096 ];
    allowedTCPPortRanges = [ { from = 56250; to = 56250;} ];
    connectionTrackingModules = [ "ftp" ];
  };
  networking.firewall.enable = true;
  system.stateVersion = "23.11"; # Did you read the comment?
}
