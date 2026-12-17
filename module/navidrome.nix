{ lib, config, ... }:
let cfg = config.services.lagarto-gay; in
{
  config = lib.mkIf cfg.navidrome.enable {
    services.navidrome = {
      enable = true;
      group = "server";

      settings = {
        musicFolder = "/srv/navidrome/music";
        Address = "0.0.0.0";
        baseUrl = cfg.navidrome.path;
        PID.Album = "musicbrainz_albumid|albumartistid,album,albumversion";
        Plugins.Enable = false;
      };
    };
    systemd.services.navidrome.serviceConfig.BindReadOnlyPaths = [ "/srv/navidrome/music" ];

    services.nginx.virtualHosts."${cfg.navidrome.subdomain}.${cfg.domain}" = lib.mkIf cfg.navidrome.useSubdomain rec {
      locations."/".proxyPass = "http://localhost:${toString config.services.navidrome.settings.Port}${cfg.navidrome.path}";
      locations."/navidrome/".proxyPass = locations."/".proxyPass;
    };
  };
}
