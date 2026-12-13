{ lib, config, ... }:
let cfg = config.services.lagarto-gay; in
{
  config = lib.mkIf cfg.jellyfin.enable {
    services.jellyfin = {
      enable = true;
      openFirewall = true;

      group = "server";
    };

    services.nginx."${cfg.jellyfin.subdomain}.${cfg.domain}" = lib.mkIf cfg.jellyfin.useSubdomain {
      proxyPass = "http://localhost:${config.services.jellyfin.port}/";
    };
  };
}
