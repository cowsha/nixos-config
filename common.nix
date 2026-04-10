{ pkgs, user, ... }: 
{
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
    xdg-desktop-portal-gtk
    gsettings-desktop-schemas
    glib             # для gsettings и работы портала
    ironbar          # Панель
    swaylock-effects # Экран блокировки
    tuigreet         # Экран приветствия
    mako             # Уведомления
    fuzzel           # Лаунчер
    swaybg           # Обои

    # Темы оформления
    gruvbox-dark-gtk
    gruvbox-plus-icons
    capitaine-cursors
    gsettings-desktop-schemas

    # Терминалы и редакторы
    kitty
    neovim

    # Софт
    legcord       # Дискорд клиент
    firefox
    file-roller   # Менеджер архивов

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

    # Поддержка превью в файловом менеджере
    ffmpegthumbnailer # Для видео
    poppler           # Для PDF
    freetype          # Для шрифтов
    libgsf            # Для ODF/Office документов
  ];

  # Системные модули программ
  programs.fish.enable = true;
  programs.zoxide.enable = true;
  programs.git.enable = true;
  programs.dconf.enable = true; # Важно для сохранения настроек тем

  # Порталы — КРИТИЧНО для тем в Wayland
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = "gtk"; # Использование GTK портала для всех запросов
    config.niri.default = pkgs.lib.mkForce "gtk";
  };

  environment.sessionVariables = {
    XDG_DATA_DIRS = [ 
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
      "/run/current-system/sw/share"
    ];
  };

  # Настройка Thunar и плагинов
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin # Связь с file-roller
      thunar-volman         # Управление флешками
      thunar-vcs-plugin     # Интеграция Git (эмблемы и меню)
    ];
  };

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
  # Регистрируем схемы в системной шине DBus для работы GTK настроек
  services.dbus.packages = [ pkgs.gsettings-desktop-schemas ];
  services.dbus.implementation = "broker"; # Порталы ждут появления графики

  services.btrfs.autoScrub.enable = true;
  services.gvfs.enable = true;    # Для монтирования дисков и корзины
  services.tumbler.enable = true; # Для генерации превью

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
