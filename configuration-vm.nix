{ pkgs, ... }: {
  imports = [ ./common.nix ];

  # Специфичные настройки ВМ для тестов в QEMU
  services.xserver.videoDrivers = [ "qxl" "modesetting" "vmware" ];

  virtualisation.vmVariant = {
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
