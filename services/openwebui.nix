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
  };
  config = lib.mkIf cfg.enable {
    services.open-webui = {
      enable = true;

      environment = {
        OLLAMA_API_BASE_URL = "http://127.0.0.1:11434";
        ANONYMIZED_TELEMETRY = "True";
        DO_NOT_TRACK = "True";
        SCARF_NO_ANALYTICS = "True";
      };
    };
  };
}
