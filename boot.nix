{ pkgs, ... }:

{
  boot.kernelParams = [
    "fbcon=nodefer"               # Мгновенная инициализация консоли
    "video=1920x1080@60"          # Фиксация разрешения 1080p
    "vt.global_cursor_default=0"  # Отключаем мигающий курсор
    "rd.systemd.show_status=true" # Показываем логи в initrd
    "loglevel=7"                  # Максимальная детализация логов
  ];

  boot.initrd = {
    kernelModules = [ "vmwgfx" "drm" ]; # Драйверы для VMware

    # Скрипт фиксации арта в Stage 1 (initrd)
    postDeviceCommands = ''
      # Очистка экрана
      echo -en "\e[H\e[J"

      # Вывод арта из внешнего ANSI-файла
      # Используем 'EOF' в кавычках, чтобы Bash не пытался интерпретировать спецсимволы внутри арта
      cat << 'EOF'
    ${builtins.readFile ./k1-adtnk.ans}
    EOF
      echo -e "\e[0m"

      # Устанавливаем Scroll Region (строки 1-22 заморожены)
      # Логи будут лететь с 23-й строки
      echo -en "\e[23;r"

      # Переносим курсор в начало рабочей зоны
      echo -en "\e[23;1H"

      echo -e "\e[1;30m[ SYSTEM INITIALIZING ]\e[0m"
      echo "----------------------------------------------------"
    '';
  };

  # Настройки для Stage 2
  boot.consoleLogLevel = 7;

  # Запрещаем очистку экрана при запуске консоли (TTY1)
  systemd.services."getty@tty1".serviceConfig.TTYReset = "no";

  # Оптимизация: автоматический поиск дубликатов в /nix/store для экономии места
  nix.settings.auto-optimise-store = true;
}
