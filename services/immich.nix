{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myModules.immich;
  pkgs-unstable = import inputs.nixpkgs-unstable {
    system = pkgs.stdenv.hostPlatform.system;
    # Inherit allowUnfree or other nixpkgs settings from your main config
    config = config.nixpkgs.config;
  };
in {
  # Disable the stable Immich module to avoid duplicate option conflicts
  disabledModules = ["services/web-apps/immich.nix"];

  # Import the module definition from nixpkgs-unstable
  imports = [
    "${inputs.nixpkgs-unstable}/nixos/modules/services/web-apps/immich.nix"
  ];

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
      package = pkgs-unstable.immich;
    };
  };
}
