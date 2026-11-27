{
  nixConfig = {
    extra-substituters = [
      "https://noctalia.cachix.org"
      "https://umbriel.cachix.org"
    ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    sops-nix.url = "github:Mic92/sops-nix";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    stylix.url = "github:danth/stylix";
    nixos-hardware.url = "github:NixOS/nixos-hardware";
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    noctalia.url = "github:noctalia-dev/noctalia/cachix";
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
          inputs.nixos-hardware.nixosModules.lenovo-thinkpad-e495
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
