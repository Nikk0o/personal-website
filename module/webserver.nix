{ lib, pkgs, config, ... }:
let
  cfg = config.services.lagarto-gay;
in
{
  config =
	let
		front = (pkgs.callPackage ../frontend/default.nix { inherit pkgs; });
	in
	lib.mkIf cfg.http-server.enable {

		environment.systemPackages = [ front ];

		services.nginx = lib.mkIf cfg.http-server.enable {
			enable = true;
			virtualHosts."${cfg.domain}".root = "${front}";
		};
	};
}
