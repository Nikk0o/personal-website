{ lib, pkgs, config, ... }:
let
  cfg = config.services.lagarto-gay;
  forceStatus   = name: cfg.enable && (cfg.enableAll || (builtins.elem name cfg.excludeServices));
  moduleStatus  = name: cfg.enable && (cfg.enableAll && !(builtins.elem name cfg.excludeServices));
  mkIfIsEnabled = name: lib.mkIf (forceStatus name) { enable = moduleStatus name; };
  subdDescription = lib.mkEnableOption ''Make this service avalible under subdomain.example.com'';
in
{
  imports = [
    ./gitforge.nix
    ./jellyfin.nix
    ./navidrome.nix
    ./ssl.nix
    ./webserver.nix
  ];

	options = {
    services.lagarto-gay = {
      enable = lib.mkEnableOption "Enable";

      domain = lib.mkOption {
        type = lib.types.str;
        example = "leksu.sh";
      };

      enableSSL = lib.mkEnableOption "Use SSL";
      acme.server.useStagingServer = lib.mkEnableOption "Eh";
      acme.email = lib.mkOption {
        type = lib.types.str;
      };

      enableAll = lib.mkEnableOption "Enable everything";
      excludeServices = lib.mkOption {
        type = with lib.types; listOf str;
        default = [];
        example = [ "http-server" "git-forge" ];
        description = "Exclude services";
      };

      git-forge = {
        enable = lib.mkEnableOption "Enable git server";
        useSubdomain = subdDescription;
        subdomain = lib.mkOption {
          type = lib.types.str;
          default = "git";
          example = "git";
        };

        path = lib.mkOption {
          type = lib.types.str;
          default = "/git/";
          example = "/git/";
        };
      };

      http-server = {
        enable = lib.mkEnableOption "Enable HTTP server";
        useSubdomain = subdDescription;
        subdomain = lib.mkOption {
          type = lib.str;
          default = "site";
          example = "site";
        };

        path = lib.mkOption {
          type = lib.types.str;
          default = "/";
          example = "/site/";
        };
      };

      jellyfin = {
        enable = lib.mkEnableOption "Enable Jellyfin server";
        useSubdomain = subdDescription;
        subdomain = lib.mkOption {
          type = lib.types.str;
          default = "jellyfin";
          example = "jellyfin";
        };

        path = lib.mkOption {
          type = lib.types.str;
          default = "/jellyfin/";
          example = "/jellyfin/";
        };
      };

      navidrome = {
        enable = lib.mkEnableOption "Enable Navidrome server";
        useSubdomain = subdDescription;
        subdomain = lib.mkOption {
          type = lib.types.str;
          default = "navidrome";
          example = "navidrome";
        };

        path = lib.mkOption {
          type = lib.types.str;
          default = "/navidrome/";
          example = "/navidrome/";
        };
      };
		};
	};

  config = {
    services.lagarto-gay = {
      git-forge   = mkIfIsEnabled "git-forge";
      http-server = mkIfIsEnabled "http-server";
      jellyfin    = mkIfIsEnabled "jellyfin";
      navidrome   = mkIfIsEnabled "navidrome";
    };

    services.nginx = lib.mkIf cfg.enable {
      enable = true;

      virtualHosts."${cfg.domain}" = lib.mkIf cfg.enable {
        locations."${cfg.git-forge.path}" = lib.mkIf cfg.git-forge.enable { proxyPass = "http://localhost:${toString config.services.forgejo.settings.server.HTTP_PORT}/"; };
        locations."${cfg.jellyfin.path}" = lib.mkIf cfg.jellyfin.enable { proxyPass = "http://localhost:8096/"; };
        locations."${cfg.navidrome.path}" = lib.mkIf cfg.navidrome.enable { proxyPass = "http://localhost:${toString config.services.navidrome.settings.Port}${cfg.navidrome.path}"; };
      };
    };
  };
}
