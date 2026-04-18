{ pkgs, ... }: {
  imports = [ ./common.nix ];

  # Специфичные настройки ThinkPad
  hardware.enableRedistributableFirmware = true; # Прошивки для Wi-Fi/Bluetooth
  hardware.cpu.amd.updateMicrocode = true;	 # Обновления микрокода процессоров AMD во время загрузки системы
  services.tlp.enable = true;                    # Энергосбережение

  environment.variables = {
    GSK_RENDERER = "ngl";
  };
}
