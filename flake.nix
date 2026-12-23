{
  description = "A very basic flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixos-wsl.url = "github:nix-community/NixOS-WSL/main";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    nixpkgs,
    sops-nix,
    ...
  } @ inputs: {
    templates = {
      rust = {
        path = ./templates/rust;
        description = "rust template";
      };
    };

    nixosConfigurations = {
      NixOSBtw = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        system = "x86_64-linux";
        modules = [
          sops-nix.nixosModules.sops
          ./hosts/wsl/configuration.nix
        ];
      };
      TrueNixos = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs;};
        system = "x86_64-linux";
        modules = [
          ./hosts/b_metal/configuration.nix
        ];
      };
    };
  };
}
