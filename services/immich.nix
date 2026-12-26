{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myModules.immich;
in {
  options.myModules.immich = {
    enable = lib.mkEnableOption "Immich";

    host = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      defaultText = lib.literalExpression "127.0.0.1";
      description = "The Host IP for Immich";
    };
  };
  config = lib.mkIf cfg.enable {
    services.immich = {
      enable = true;
      host = cfg.host;
    };
  };
}
