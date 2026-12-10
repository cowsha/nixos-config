{ pkgs, username, config, inputs, ... }:
let
  flakeDir = "${config.home.homeDirectory}/nixos-config";
in
{
  imports = [
    inputs.umbriel.homeModules.default
    inputs.noctalia.homeModules.default
  # ./terminal-sequences.nix #темы noctalia
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.11";

  # Настройка шрифтов и иконок
  gtk = {
    enable = true;
    font = {
      package = pkgs.nerd-fonts.jetbrains-mono;
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };
    iconTheme = {
      package = pkgs.gruvbox-plus-icons;
      name = "Gruvbox-Plus-Dark";
    };
  };

  # Настройка курсора
  home.pointerCursor = {
    package = pkgs.capitaine-cursors;
    name = "capitaine-cursors";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  # Переменные окружения и пакеты
  home.sessionVariables = {
    XDG_CURRENT_DESKTOP = "umbriel";
    GTK_USE_PORTAL = "1";
  };

  programs.umbriel = {
    enable = true;
    settings = {
      include.optional.files = [ "noctalia.toml" ];
      general.autostart = [ "noctalia" ];
      layout = {
        mode = "scrolling";
        gap = 5;
      };
            keybinds = {
        # --- Запуск приложений и меню ---
        "Mod" = "spawn:noctalia msg panel-toggle launcher"; # Открыть/закрыть лаунчер Noctalia
        "Mod+Return" = "spawn:kitty";                       # Запустить терминал Kitty
        "Mod+Q" = "window-close";                           # Закрыть активное окно
        "Mod+Escape" = "quit";                              # Выйти из Umbriel (с подтверждением)

        # --- Навигация по окнам ---
        "Mod+F1" = "cycle-window-focus";                    # Циклическое переключение фокуса
        "Mod+H" = "window-focus-left";                      # Фокус на окно слева
        "Mod+J" = "window-focus-down";                      # Фокус на окно снизу
        "Mod+K" = "window-focus-up";                        # Фокус на окно сверху
        "Mod+L" = "window-focus-right";                     # Фокус на окно справа
        "Mod+Left" = "window-focus-left";                   # (Альтернатива) Фокус влево
        "Mod+Down" = "window-focus-down";                   # (Альтернатива) Фокус вниз
        "Mod+Up" = "window-focus-up";                       # (Альтернатива) Фокус вверх
        "Mod+Right" = "window-focus-right";                 # (Альтернатива) Фокус вправо

        # --- Перемещение и изменение размеров окон ---
        "Mod+Shift+H" = "column-move-left";                 # Переместить колонку влево
        "Mod+Shift+L" = "column-move-right";                # Переместить колонку вправо
        "Mod+Shift+Up" = "window-move-up";                  # Переместить окно вверх
        "Mod+Shift+Down" = "window-move-down";              # Переместить окно вниз
        "Mod+Comma" = "consume-left";                       # Поглотить окно слева в текущую колонку
        "Mod+Period" = "consume-right";                     # Поглотить окно справа в текущую колонку
        "Mod+R" = "cycle-width";                            # Циклически менять ширину колонки
        "Mod+F" = "toggle-fullscreen";                      # Переключить полноэкранный режим

        # --- Управление окнами и рабочими столами ---
        "Mod+T" = "toggle-floating";                        # Сделать окно плавающим / вернуть в тайлинг
        "Mod+P" = "toggle-pin";                             # Закрепить окно (pin)
        "Mod+W" = "toggle-tabs";                            # Переключить вкладки для колонки
        "Mod+O" = "overview-toggle";                        # Открыть/закрыть обзор всех окон
        "Mod+1" = "workspace-switch 1";                     # Переключиться на рабочий стол 1
        "Mod+2" = "workspace-switch 2";                     # Переключиться на рабочий стол 2
        "Mod+3" = "workspace-switch 3";                     # Переключиться на рабочий стол 3
        # ... и так далее до 9
        "Mod+Shift+1" = "workspace-move-and-follow 1";      # Переместить окно на рабочий стол 1 и перейти
        "Mod+Shift+2" = "workspace-move-and-follow 2";      # Переместить окно на рабочий стол 2 и перейти
        "Mod+Shift+3" = "workspace-move-and-follow 3";      # Переместить окно на рабочий стол 3 и перейти
        # ... и так далее до 9

        # --- Мышь и прокрутка (требуют модификатора) ---
        "Mod+MouseMiddle" = "layout-scroll-drag";           # Прокрутка макета зажатой средней кнопкой мыши
      };
    };
  };

  programs.noctalia = {
    enable = true;
    systemd.enable = false;
    settings = {
      shell.font_family = "JetBrainsMono Nerd Font";
      theme = {
        mode = "dark";
        shell_mode = "follow";
        source = "builtin";
        builtin = "Gruvbox";
        sync_color_scheme = true;
        templates = {
          enable_builtin_templates = true;
          builtin_ids = [
            "btop"
            "gtk3"
            "gtk4"
            "kitty"
            "qt"
            "umbriel"
          ];
        };
      };
      wallpaper = {
        enabled = true;
        default.path = "${../../assets/wallpaper.png}";
      };
    };
  };

  programs.home-manager.enable = true; 
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -g fish_transient_prompt 1
    '';

    shellAliases = {
      nix-build-vm = "sudo nixos-rebuild switch --flake ${flakeDir}#vm";
      nix-build-tp = "sudo nixos-rebuild switch --flake ${flakeDir}#thinkpad";
      nix-switch-home = "nix run home-manager -- switch --flake ${flakeDir}#${username}";
    };
    plugins = [
     #{ name = "tide"; src = pkgs.fishPlugins.tide.src; } ACTING SUS
      { name = "bass"; src = pkgs.fishPlugins.bass.src; }
      { name = "fzf-fish"; src = pkgs.fishPlugins.fzf-fish.src; }
      { name = "done"; src = pkgs.fishPlugins.done.src; }
      # Добавляем Gruvbox как плагин через fetchFromGitHub
      {
        name = "gruvbox";
        src = pkgs.fetchFromGitHub {
          owner = "jomik";
          repo = "fish-gruvbox";
          rev = "master"; 
	  sha256 = "sha256-vL2/Nm9Z9cdaptx8sJqbX5AnRtfd68x4ZKWdQk5Cngo=";
        };
      }
      {
        name = "base16-fish";
        src = pkgs.fetchFromGitHub {
          owner = "tomyun";
          repo = "base16-fish";
          rev = "master";
          sha256 = "sha256-PebymhVYbL8trDVVXxCvZgc0S5VxI7I1Hv4RMSquTpA=";
        };
      }
    ];
  };

  programs.kitty = {
    enable = true;
    font.name = "JetBrainsMono Nerd Font";
    extraConfig = ''
      include themes/noctalia.conf
    '';
  };

  programs.starship = {
  enable = true;
  enableFishIntegration = true;
  settings = {
    format = "$os$custom$git_branch$git_status$fill$status$line_break$character";

    status = {
      disabled = false;
      success_symbol = "[░](fg:green)[  ](bg:green fg:bright-white)";
      symbol = "[░](fg:red)[  ](bg:red fg:bright-white)";
      format = "$symbol";
    };

    os = {
      disabled = false;
      format = "[$symbol](bg:bright-white fg:blue)";
      symbols.NixOS = "  ";
    };

    custom = {
      dir_no_git = {
        when = "! git rev-parse --is-inside-work-tree 2>/dev/null";
        command = "echo \"$PWD\" | sed \"s|^$HOME|~|\"";
        format = "[░](bg:blue fg:bright-white)[ $output ](bg:bright-blue fg:white)[░](fg:blue)";
      };
      dir_git = {
        when = "git rev-parse --is-inside-work-tree 2>/dev/null";
        command = "echo \"$PWD\" | sed \"s|^$HOME|~|\"";
        format = "[░](bg:blue fg:bright-white)[ $output ](bg:bright-blue fg:white)";
      };
    };

    git_branch = {
      format = "[░](fg:blue bg:yellow)[  $branch ](bg:yellow fg:black)";
    };

    git_status = {
      format = "[($all_status$ahead_behind)](bg:yellow fg:black)[░](fg:yellow)";
    };

    fill = {
      symbol = "░";
      style = "fg:bright-black";
    };

    character = {
      success_symbol = "[❯](white) ";
      error_symbol = "[❯](white) ";
    };
  };
};
  # Актуальные замены утилит
  programs.bat.enable = true;
  programs.bat.config.theme = "ansi";
  programs.eza = {
    enable = true;
    icons = "auto";
  };
  programs.fzf.enable = true;
  programs.zoxide.enableFishIntegration = true;

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    plugins = with pkgs.vimPlugins; [
      gruvbox-material
      nerdtree
    ];
    extraConfig = ''
      set termguicolors
      set background=dark
      let g:gruvbox_material_background = 'soft'
      colorscheme gruvbox-material
    '';
  };
}