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
      };
    };
  };
}
