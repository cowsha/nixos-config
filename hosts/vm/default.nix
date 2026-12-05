{ lib, pkgs, user, ... }: {
  # Специфичные настройки ВМ для тестов в QEMU

  virtualisation.vmware.guest.enable = true;
  services.xserver.videoDrivers = [ "qxl" "modesetting" "vmware" ];

  virtualisation.vmVariant = {
    services.btrfs.autoScrub.enable = lib.mkForce false;
    virtualisation = {
      memorySize = 4096;
      cores = 2;
      qemu.options = [ "-vga qxl" ];
    };
  };
  
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "yes";
      PasswordAuthentication = true;
    };
  };
  networking.firewall.allowedTCPPorts = [ 22 ];

  environment.variables = {
    WLR_NO_HARDWARE_CURSOR = "1";
    GSK_RENDERER = "ngl";
  };

}
