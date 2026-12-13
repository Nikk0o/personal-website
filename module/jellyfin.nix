{ lib, config, ... }:
let cfg = config.services.lagarto-gay; in
{
  config = lib.mkIf cfg.jellyfin.enable {
    services.jellyfin = {
      enable = true;
      openFirewall = true;

      group = "server";
    };
  };
}
