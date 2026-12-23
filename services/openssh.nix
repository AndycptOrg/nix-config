{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myModules.openssh;
in {
  options.myModules.openssh = {
    enable = lib.mkEnableOption "SSH server";
  };
  config = lib.mkIf cfg.enable {
    services.openssh = {
      enable = true;

      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;

        PermitRootLogin = "no";
        PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";

        PerSourcePenaltyExemptList = "192.168.0.0/24";
      };
    };
  };
}
