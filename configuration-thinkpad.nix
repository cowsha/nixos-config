{ pkgs, ... }: {
  imports = [ ./common.nix ];

  # Специфичные настройки ThinkPad
  hardware.enableRedistributableFirmware = true; # Прошивки для Wi-Fi/Bluetooth
  services.tlp.enable = true;                    # Энергосбережение

  environment.variables = {
    GSK_RENDERER = "ngl";
  };
}