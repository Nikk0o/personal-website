{ lib, pkgs, config, ... }:
let cfg = config.services.lagarto-gay; in
{
  config = {
    security.acme = lib.mkIf (cfg.enable && cfg.enableSSL) {
      acceptTerms = true;
      defaults.email = cfg.acme.email;
      defaults.server = lib.mkIf cfg.useStagingServer "https://acme-staging-v02.api.letsencrypt.org/directory";
      certs = {
        "${cfg.domain}" = {
          group = config.services.nginx.group;
          extraDomainNames = []
          ++ (if cfg.git-forge.enable && cfg.git-forge.useSubdomain then [ cfg.git-forge.subdomain ] else [])
          ++ (if cfg.jellyfin.enable && cfg.jellyfin.useSubdomain then [ cfg.jellyfin.subdomain ] else [])
          ++ (if cfg.navidrome.enable && cfg.navidrome.useSubdomain then [ cfg.navidrome.subdomain ] else []);
        
          # File permissions
          postRun = ''
            ${pkgs.acl}/bin/setfacl -m g:server:rx /var/lib/acme/${cfg.domain}
            ${pkgs.acl}/bin/setfacl -m g:server:r /var/lib/acme/${cfg.domain}/*.pem
          '';

          # Reload services after renewal
          reloadServices = [ "nginx" ]
            ++ (if cfg.navidrome.enable then [ "navidrome" ] else [])
            ++ (if cfg.git-forge.enable then [ "forgejo" ] else [])
            ++ (if cfg.jellyfin.enable then [ "jellyfin" ] else []);
        };
      };

      # HTTP challenge
      defaults.webroot = "/var/lib/acme/acme-challenge/";
    };

    networking.firewall.allowedTCPPorts = if (cfg.enable && cfg.enableSSL) then [ 80 443 ] else [ 80 ];

    services.nginx = lib.mkIf (cfg.enable && cfg.enableSSL) {
      virtualHosts."${cfg.domain}" = {
        forceSSL = true;
        enableACME = true;
        useACMEHost = cfg.domain;

        locations."./well-known/".root = "/var/lib/acme/acme-challenge/";
      };

      virtualHosts."${cfg.git-forge.subdomain}.${cfg.domain}" = lib.mkIf cfg.git-forge.useSubdomain {
        forceSSL = true;
        enableACME = true;
        useACMEHost = cfg.domain;
      };

      virtualHosts."${cfg.jellyfin.subdomain}.${cfg.domain}" = lib.mkIf cfg.jellyfin.useSubdomain {
        forceSSL = true;
        enableACME = true;
        useACMEHost = cfg.domain;
      };

      virtualHosts."${cfg.navidrome.subdomain}.${cfg.domain}" = lib.mkIf cfg.navidrome.useSubdomain {
        forceSSL = true;
        enableACME = true;
        useACMEHost = cfg.domain;
      };
    };
  };
}
