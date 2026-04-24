{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    stylix.url = "github:danth/stylix";
  };

  outputs = { self, nixpkgs, disko, home-manager, stylix, ... }@inputs: 
  let
    #_____ИМЯ_ПОЛЬЗОВАТЕЛЯ__________________________________________________
    user = "cowsha"; 
  in
  {
    nixosConfigurations = {
      
      # Сборка для виртуалки: sudo nixos-rebuild switch --flake .#vm
      vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs user; };
        modules = [
          disko.nixosModules.disko
          ./disko-vm.nix
          ./configuration-vm.nix
          inputs.sops-nix.nixosModules.sops
          stylix.nixosModules.stylix
          home-manager.nixosModules.home-manager
          ({ ... }: {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { username = user; }; 
            home-manager.users.${user} = {
              imports = [ 
                ./home.nix 
                stylix.homeManagerModules.stylix 
              ];
            };
          })
        ];
      };

      # Сборка для ноута: sudo nixos-rebuild switch --flake .#thinkpad
      thinkpad = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs user; };
        modules = [
          disko.nixosModules.disko
          ./disko-thinkpad.nix
          ./configuration-thinkpad.nix
          ./hardware-configuration.nix
          inputs.sops-nix.nixosModules.sops
          stylix.nixosModules.stylix
          home-manager.nixosModules.home-manager
          ({ ... }: {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { username = user; };
            home-manager.users.${user} = {
              imports = [ 
                ./home.nix 
                stylix.homeManagerModules.stylix 
              ];
            };
          })
        ];
      };
    };

    # Конфигурация для работы команды home-manager switch
    homeConfigurations.${user} = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.x86_64-linux;
      extraSpecialArgs = { username = user; inherit inputs; };
      modules = [ 
        ./home.nix 
        stylix.homeManagerModules.stylix
      ];
    };
  };
}
