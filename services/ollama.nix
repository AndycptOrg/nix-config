{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myModules.ollama;
in {
  options.myModules.ollama = {
    enable = lib.mkEnableOption "Ollama";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.ollama-cpu;
      defaultText = lib.literalExpression "pkgs.ollama-cpu";
      description = "The Ollama package varient (-cuda, -rocm, -cpu)";
    };

    environment = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {};
      example = {
        OLLAMA_VULKAN = "1";
        OLLAMA_IGPU_ENABLE = "1";
        OLLAMA_KEEP_ALIVE = "5m";
      };
      description = "Environment variables passed to the Ollama Service";
    };
  };
  config = lib.mkIf cfg.enable {
    services.ollama = {
      enable = true;

      package = cfg.package;

      host = "127.0.0.1";
      # port = 11434;
      models = "/var/lib/ollama/models";

      environmentVariables = cfg.environment;
    };
  };
}
