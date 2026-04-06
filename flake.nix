{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, disko, home-manager, ... }: {
    nixosConfigurations = {
      
      # Сборка для виртуалки: sudo nixos-rebuild switch --flake .#vm
      vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          disko.nixosModules.disko
          ./disko-vm.nix
          ./configuration-vm.nix
          home-manager.nixosModules.home-manager
          ({ config, ... }: {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # Передаем username внутрь home.nix
            home-manager.extraSpecialArgs = { 
              username = config._module.args.username; 
            };
            home-manager.users.${config._module.args.username} = import ./home.nix;
          })
        ];
      };

      # Сборка для ноута: sudo nixos-rebuild switch --flake .#thinkpad
      thinkpad = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          disko.nixosModules.disko
          ./disko-thinkpad.nix
          ./configuration-thinkpad.nix
          ./hardware-configuration.nix 
          home-manager.nixosModules.home-manager
          ({ config, ... }: {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # Передаем username внутрь home.nix
            home-manager.extraSpecialArgs = { 
              username = config._module.args.username; 
            };
            home-manager.users.${config._module.args.username} = import ./home.nix;
          })
        ];
      };

    };
  };
}