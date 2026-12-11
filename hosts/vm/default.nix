{ ... }: {
  # VMware guest configuration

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

  # Переменные окружения для работы Wayland (Umbriel) с 3D-ускорением в VMware
  environment.sessionVariables = {
    # Обязательно для vmwgfx, иначе курсор может быть невидимым
    WLR_NO_HARDWARE_CURSORS = "1";
    
    # Указываем Umbriel использовать OpenGL ES 2.0 (обход бага VMware)
    WLR_RENDERER = "gles2";
    
    # Исправляет черный экран в Electron/Chromium приложениях под Wayland
    NIXOS_OZONE_WL = "1";
    
    # Рендеринг GTK (оставляем, как было у вас)
    GSK_RENDERER = "ngl";
  };
}