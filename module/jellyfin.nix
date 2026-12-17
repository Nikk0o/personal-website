{ lib, config, ... }:
let cfg = config.services.lagarto-gay; in
{
  config = lib.mkIf cfg.jellyfin.enable {
    services.jellyfin = {
      enable = true;
      openFirewall = false;

      group = "server";
    };

    services.nginx.virtualHosts."${cfg.jellyfin.subdomain}.${cfg.domain}" = lib.mkIf cfg.jellyfin.useSubdomain {
      locations."/".proxyPass = "http://localhost:8096/";
    };
  };
}
