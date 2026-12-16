  {
    networking = {
      useDHCP = false;
      interfaces.wlo1.useDHCP = false; # Replace 'enp2s1'
      interfaces.enp0s20f0u5 = {
        useDHCP = false;
        ipv4.addresses = [
          {
            address = "192.168.1.67";
            prefixLength = 24;
          }
        ];
      };
      defaultGateway = "192.168.1.254";
      nameservers = [ "1.1.1.1" "8.8.8.8" ];
    };
  }
