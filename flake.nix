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
    agenix.url = "github:ryantm/agenix";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    stylix.url = "github:danth/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";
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
    nixosModules = {
      common = ./common.nix;
      umbriel = ./modules/features/umbriel.nix;
      noctalia = ./modules/features/noctalia.nix;
      home-config = ./modules/features/home.nix;
      stylix = ./modules/features/stylix.nix;
      desktop-apps = ./modules/features/desktop-apps.nix;
      thinkpad-hardware = ./hosts/thinkpad/hardware.nix;
      thinkpad-disko = ./hosts/thinkpad/disko.nix;
      vm-hardware = ./hosts/vm/hardware.nix;
      vm-disko = ./hosts/vm/disko.nix;
    };

    nixosConfigurations = {
      
      # Сборка для виртуалки: sudo nixos-rebuild switch --flake .#vm
      vm = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs user; };
        modules = [
          self.nixosModules.common
          self.nixosModules.umbriel
          self.nixosModules.noctalia
          self.nixosModules.vm-disko
          self.nixosModules.vm-hardware
          disko.nixosModules.disko
          ./hosts/vm/default.nix
          self.nixosModules.stylix
          home-manager.nixosModules.home-manager
          ({ ... }: {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { username = user; inherit inputs; };
            home-manager.users.${user} = {
              imports = [ 
                self.nixosModules.home-config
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
          self.nixosModules.common
          self.nixosModules.umbriel
          self.nixosModules.noctalia
          self.nixosModules.thinkpad-disko
          self.nixosModules.thinkpad-hardware
          self.nixosModules.desktop-apps
          inputs.nixos-hardware.nixosModules.lenovo-thinkpad-e495
          disko.nixosModules.disko
          ./hosts/thinkpad/default.nix
          self.nixosModules.stylix
          home-manager.nixosModules.home-manager
          ({ ... }: {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { username = user; inherit inputs; };
            home-manager.users.${user} = {
              imports = [ 
                self.nixosModules.home-config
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
        self.nixosModules.home-config
      #  stylix.homeManagerModules.stylix - отвечает только за tty так что тут не нужен.
      ];
    };
  };
}
