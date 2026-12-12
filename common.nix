{ pkgs, user, inputs, config, ... }:
{
  imports = [ inputs.agenix.nixosModules.default ];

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

  # 3. Графика, звук и файловый менеджер
  hardware.graphics.enable = true;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    alsa.enable = true;
  };
  environment.systemPackages = with pkgs; [
    pipewire.jack
    file-roller
    adw-gtk3
    ffmpegthumbnailer
    poppler
    libgsf
    # Скриншоты и буфер обмена для Wayland
    grim
    slurp
    wl-clipboard
  ];

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
      thunar-vcs-plugin
    ];
  };

  # 4. Общие пакеты
  # Системные модули программ
  programs.fish.enable = true;
  programs.zoxide.enable = true;
  programs.dconf.enable = true; # Важно для сохранения настроек тем

  programs.git = {
    enable = true;
    config = {
      user.name = "cowsha";
      user.email = "korvo.scuro@gmail.com";
      credential.helper = "!f() { echo username=cowsha; echo password=$(cat ${config.age.secrets.github_token.path}); }; f";
    };
  };

  # Порталы — КРИТИЧНО для тем в Wayland
  xdg.portal = {
    enable = true;
    config.common.default = [ "gtk" "gnome" ]; # Явно указываем приоритет
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # 5. Настройки Nix и оптимизация системы
  nix.settings.auto-optimise-store = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nixpkgs.config.allowUnfree = true;
  system.stateVersion = "24.11";

  # Доверенные кэши
  nix.settings = {
    substituters = [
      "https://cache.nixos.org"
      "https://noctalia.cachix.org"
      "https://umbriel.cachix.org"
    ];
    trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "umbriel.cachix.org-1:JfNq/2yg2S6D6z4Z2dVSZrZlDPQTKtexB6GAVLD98nw="
    ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
  
  age.identityPaths = [ "/etc/age/identity.key" ];

  age.secrets = {
    user_password = {
      file = ./secrets/user_password.age;
      owner = user;
      neededForUsers = true;
    };
    github_token = {
      file = ./secrets/github_token.age;
      owner = user;
      mode = "0400";
    };
    nix_tokens = {
      file = ./secrets/nix_tokens.age;
      mode = "0400";
    };
  };

  # Подключаем токен Nix динамически, через путь, который создает agenix
  nix.extraOptions = ''
    !include ${config.age.secrets.nix_tokens.path}
  '';

  # 6. Настройка пользователя
  users.mutableUsers = false;
  _module.args.username = user;
  # Общий временный пароль заменить через Agenix до постоянного использования.
  users.users.${user} = {
    isNormalUser = true;
    hashedPasswordFile = config.age.secrets.user_password.path;
    shell = pkgs.fish; 	#Fish shell
    extraGroups = [ 
      "wheel"           # Sudo
      "networkmanager"  # Сеть
      "video"           # Графика/Яркость
      "render" 		# Доступ к рендерингу
      "audio"           # Звук
      "input"           # Устройства ввода
      "libvirtd"        # Виртуализация 
      "podman"          # Контейнеры
    ];
  };

  virtualisation.podman.enable = true;

  # 7. Системные сервисы
  services.dbus.enable = true;
  services.dbus.packages = [ pkgs.gsettings-desktop-schemas ]; # Cхемы для работы GTK настроек
  services.dbus.implementation = "broker";                     # Порталы ждут появления графики
  services.gvfs.enable = true;                                 # Для монтирования дисков и корзины
  services.udisks2.enable = true;                              # Для управления съёмными накопителями из файлового менеджера
  services.tumbler.enable = true;                              # Для генерации превью
  zramSwap.enable = true;
  services.fstrim.enable = true;                               # Выполняет TRIM раз в неделю
  services.btrfs.autoScrub.enable = true;
  
  # 8. GREETD (запуск Umbriel)
  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd 'start-umbriel'";
        user = "greeter";
      };
    };
  };

  # Разрешения для работы сессий и локскрина
  security.polkit.enable = true;
}
