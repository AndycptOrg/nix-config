{home-manager, ...}: {
  imports = [
    ./services/immich.nix
    ./services/pihole.nix
    ./services/ollama.nix
    ./services/openssh.nix
    ./services/openwebui.nix
  ];
  users.users = {
    nixos = {
      isNormalUser = true;
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAV1vzMUUgj4mUMo+rsdRrVQ/t8Ck9mul73A6xO/Kvdh"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJeWjj2ot1o/k0AlOv3cjH6VOIMyhLaeT7IYmUyMFoGZ"
      ];
      extraGroups = [
        "networkmanager"
        "wheel" # Enable ‘sudo’ for the user.
      ];
    };
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
  };
  home-manager.users = {
    nixos = {pkgs, ...}: {
      home.packages = with pkgs; [
        git
        alejandra
        (pkgs.writeShellApplication
          {
            name = "rebuild";
            runtimeInputs = with pkgs; [
              git
              alejandra
            ];
            text = builtins.readFile ./rebuild.sh;
          })
      ];

      programs.vim = {
        enable = true;

        defaultEditor = true;

        settings = {
          number = true;
          relativenumber = true;
        };
        extraConfig = ''
          set linebreak
        '';
      };

      programs.git = {
        enable = true;

        ignores = [
          "*.swp"
        ];
      };

      programs.ssh.settings = {
        enable = true;

        # config file
        matchBlocks = {
        };
      };

      programs.bash.enable = true;

      # The state version is required and should stay at the version you
      # originally installed.
      home.stateVersion = "26.05";
    };
  };
}
