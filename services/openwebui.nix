{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myModules.open-webui;
in {
  options.myModules.open-webui = {
    enable = lib.mkEnableOption "OpenWebUI";

    host = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      defaultText = lib.literalExpression "127.0.0.1";
      description = "The Host IP for open webui";
    };
  };
  config = lib.mkIf cfg.enable {
    services.open-webui = {
      enable = true;
      host = cfg.host;

      environment = {
        OLLAMA_API_BASE_URL = "http://127.0.0.1:11434";
        ANONYMIZED_TELEMETRY = "True";
        DO_NOT_TRACK = "True";
        SCARF_NO_ANALYTICS = "True";
      };
    };
  };
}
