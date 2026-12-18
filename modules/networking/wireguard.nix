{ config, pkgs, ... }:

{
  # Optional: installs `wg` and `wg-quick` so you can run `sudo wg show` anytime without nix-shell
  environment.systemPackages = [ pkgs.wireguard-tools ];
  boot.kernelParams = [ "usbcore.autosuspend=-1" ];

  networking = {
    nat = {
      enable = true;
      externalInterface = "enp0s20f0u5";
      internalInterfaces = [ "wg0" ];
    };

    firewall = {
      checkReversePath = "loose";
      allowedUDPPorts = [ 51820 ];
      # Allow Navidrome (4533) and Jellyfin (8096) over the WireGuard interface
      interfaces.wg0.allowedTCPPorts = [ 4533 8096 ];
    };

    wireguard.interfaces = {
      wg0 = {
        ips = [ "10.100.0.1/24" ];
        listenPort = 51820;
        privateKeyFile = "/etc/wireguard/server.key";

        peers = [
          {
            # Phone
            publicKey = "xtq8R9EV2r0thbLTO+9QO/42y6V3sKPID6h6KdM3JRQ=";
            allowedIPs = [ "10.100.0.2/32" ];
          }
        ];
      };
    };
  };
}
