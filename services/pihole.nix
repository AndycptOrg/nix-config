{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myModules.pihole;
in {
  options.myModules.pihole = {
    enable = lib.mkEnableOption "Pihole and Pihole web";
  };
  config = lib.mkIf cfg.enable {
    services.pihole-ftl = {
      enable = true;

      useDnsmasqConfig = true;
      openFirewallDNS = true;
      openFirewallDHCP = true;
      queryLogDeleter.enable = true;

      settings = {
        # See <https://docs.pi-hole.net/ftldns/configfile/>

        # External DNS Servers quad9 and cloudflare
        dns.upstreams = [
          "9.9.9.9"
          "1.1.1.1"
          # "192.168.0.1"
        ];

        # Allows all traffic
        dns.listeningMode = "all";

        # Optionally resolve local hosts (domain is optional)
        # dns.hosts = [ "192.168.1.188 hostname.domain" ];
      };

      lists = [
        # Lists can be added via URL
        {
          url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/adblock/pro.txt";
          type = "block";
          enabled = true;
          description = "hagezi blocklist";
        }
        {
          # url = "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts";
          type = "block";
          enabled = true;
          # Alternatively, use the file from nixpkgs. Note its contents won't be
          # automatically updated by Pi-hole, as it would with an online URL.
          url = "file://${pkgs.stevenblack-blocklist}/hosts";
          description = "Steven Black's unified adlist";
        }
      ];
    };

    services.pihole-web = {
      enable = true;
      ports = ["443s"];
    };
  };
}
