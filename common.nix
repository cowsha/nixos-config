{ pkgs, user, ... }: 
{
  imports = [
    ./boot.nix
  ];

  # 1. Загрузчик и ядро
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.consoleMode = "max";
  boot.loader.efi.canTouchEfiVariables = true;

  # 2. Сеть и локализация
  networking.hostName = "tartarus"; 
  networking.networkmanager.enable = true;
  time.timeZone = "Asia/Novokuznetsk";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_CTYPE = "en_US.UTF-8";
  };
  i18n.supportedLocales = [
    "en_US.UTF-8/UTF-8"
    "ru_RU.UTF-8/UTF-8"
  ];
  console = {
    font = "cyr-sun16";
    keyMap = "us";
  };

  # 3. Графика и звук
  hardware.graphics.enable = true;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
    jack.enable = true;
  };

  # 4. Окружение и шрифты
  programs.niri.enable = true;
  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  # 5. Пакеты (Общие для всех машин)
  environment.systemPackages = with pkgs;
  [
    # Интерфейс и оболочка
    ironbar          # Панель
    swaylock-effects # Экран блокировки
    tuigreet         # Экран приветствия
    mako             # Уведомления
    fuzzel           # Лаунчер
    swaybg           # Обои

    # Терминалы и редакторы
    kitty
    neovim

    # Софт
    legcord       # Дискорд клиент
    firefox

    # Утилиты
    btop          # Мониторинг
    brightnessctl # Яркость
    playerctl     # Медиа-клавиши
    clipse        # Менеджер буфера обмена
    wl-clipboard  # Инструменты Wayland для буфера
    ripgrep       # Замена grep
    fd            # Замена find
    pavucontrol   # Микшер
    cava          # Визуализатор

    # Скриншоты
    grim
    slurp

    # Основа
    
  ];

  # Системные модули программ
  programs.fish.enable = true;
  programs.zoxide.enable = true;
  programs.git.enable = true;

  # 6. Настройки Nix и оптимизация системы
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "24.11";

  # 7. Настройка пользователя
  _module.args.username = user;
  users.users.${user} = {
    isNormalUser = true;
    shell = pkgs.fish; 	#Fish shell
    extraGroups = [ 
      "wheel"           # Sudo
      "networkmanager"  # Сеть
      "video"           # Графика/Яркость
      "audio"           # Звук
      "input"           # Устройства ввода
      "libvirtd"        # Виртуализация 
      "docker"          # Контейнеры 
    ];
    initialPassword = "nixos";
  };

  # 8. Системные сервисы
  services.dbus.enable = true;
  services.btrfs.autoScrub.enable = true;

  # 9. GREETD (Автозапуск Niri через TUI)
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri";
        user = "greeter";
      };
    };
  };

  # Разрешения для работы сессий и локскрина
  security.polkit.enable = true;
  security.pam.services.swaylock = {};
}
