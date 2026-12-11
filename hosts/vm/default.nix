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

  environment.variables = {
    WLR_NO_HARDWARE_CURSOR = "1";
    # Allow software Mesa rendering in the VMware guest.
    LIBGL_ALWAYS_SOFTWARE = "1";
    WLR_RENDERER_ALLOW_SOFTWARE = "1";
    GSK_RENDERER = "ngl";
  };

}
