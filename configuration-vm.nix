{ pkgs, ... }: {
  imports = [ ./common.nix ];

  networking.hostName = "barzakh";

  # Специфичные настройки ВМ
  virtualisation.vmware.guest.enable = true;
  services.xserver.videoDrivers = [ "vmware" ];
  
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

  # Дополнительные пакеты только для виртуалки
  environment.systemPackages = with pkgs; [
    open-vm-tools # VMWARE компоненты
  ];
}