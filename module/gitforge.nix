{ lib, config, ... }:
let cfg = config.services.lagarto-gay; in
{
  config = lib.mkIf cfg.git-forge.enable {
    services.forgejo = {
      enable = true;
      user = "forgejo";
      group = "forgejo";

      database.type = "sqlite3";
      settings = {
        server = {
          DOMAIN = "localhost";
          ROOT_URL = "http://localhost${cfg.git-forge.path}";
          HTTP_PORT = 3000;
          SSH_PORT = lib.head config.services.openssh.ports;
        };

        service.DISABLE_REGISTRATION = true;
      };
    };

    services.nginx.virtualHosts."${cfg.git-forge.subdomain}.${cfg.domain}" = lib.mkIf cfg.git-forge.useSubdomain {
      locations."/".proxyPass = "http://localhost${cfg.git-forge.path}";
    };
  };
}
