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

  # Переменные окружения для стабильного программного рендеринга
  environment.sessionVariables = {
    # Обязательно для vmwgfx, чтобы курсор не исчезал
    WLR_NO_HARDWARE_CURSORS = "1";
    
    # Принудительно включаем программный рендеринг (софтверный путь)
    LIBGL_ALWAYS_SOFTWARE = "1";
    WLR_RENDERER_ALLOW_SOFTWARE = "1";
    
    # Используем Pixman вместо llvmpipe/gles2 (дает более чистую 2D-картинку)
    WLR_RENDERER = "pixman";
    
    # Исправляет черный экран в Electron/Chromium приложениях (Discord, VSCode)
    NIXOS_OZONE_WL = "1";
    
    # Используем Cairo для отрисовки GTK4 приложений (убирает артефакты)
    GSK_RENDERER = "cairo";
  };
}