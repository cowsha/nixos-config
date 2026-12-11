{ pkgs, username, config, inputs, ... }:
let
  flakeDir = "${config.home.homeDirectory}/nixos-config";
in
{
  imports = [
    inputs.umbriel.homeModules.default
    inputs.noctalia.homeModules.default
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "26.11";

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
        # ==========================================
        # 🚀 ЗАПУСК И СИСТЕМНЫЕ ДЕЙСТВИЯ
        # ==========================================
        "Mod" = "spawn noctalia msg panel-toggle launcher";          # Лаунчер Noctalia
        "Mod+Return" = "spawn kitty";                                # Терминал Kitty
        "Mod+Escape" = "session-quit";                               # Выход (с подтверждением)
        "Mod+Shift+Escape" = "session-quit skip-confirmation";       # Выход (без подтверждения)
        "Mod+Shift+Slash" = "cheatsheet-toggle";                     # Шпаргалка

        # ==========================================
        # 🪟 ФОКУС ОКОН (НАВИГАЦИЯ)
        # ==========================================
        # Действие cycle-window-focus в документации отсутствует.
        # Используем window-focus-next (следующее окно) и window-focus-last (предыдущее).
        "Mod+F1" = "window-focus-next";                              # Следующее окно
        "Mod+Shift+F1" = "window-focus-last";                        # Предыдущее окно
        "Mod+H" = "window-focus-left";                               # Фокус влево
        "Mod+J" = "window-focus-down";                               # Фокус вниз
        "Mod+K" = "window-focus-up";                                 # Фокус вверх
        "Mod+L" = "window-focus-right";                              # Фокус вправо
        "Mod+Left" = "window-focus-left";
        "Mod+Down" = "window-focus-down";
        "Mod+Up" = "window-focus-up";
        "Mod+Right" = "window-focus-right";

        # ==========================================
        # 📐 ПЕРЕМЕЩЕНИЕ И РАЗМЕРЫ ОКОН
        # ==========================================
        "Mod+Shift+H" = "column-move-left";                          # Колонку влево
        "Mod+Shift+L" = "column-move-right";                         # Колонку вправо
        "Mod+Shift+Up" = "window-move-up";                           # Окно вверх
        "Mod+Shift+Down" = "window-move-down";                       # Окно вниз
        "Mod+Comma" = "window-consume-left";                         # Поглотить слева
        "Mod+Period" = "window-consume-right";                       # Поглотить справа
        "Mod+R" = "window-cycle-primary-extent";                     # Ширина колонки
        "Mod+Shift+R" = "window-cycle-primary-extent-back";          # Ширина колонки (назад)
        "Mod+F" = "window-toggle-fullscreen";                        # Полный экран

        # ==========================================
        # 📑 УПРАВЛЕНИЕ ОКНАМИ И ВКЛАДКАМИ
        # ==========================================
        "Mod+Q" = "window-close";                                    # Закрыть окно
        "Mod+Shift+Q" = { action = "window-kill"; repeat = false; }; # Убить процесс
        "Mod+T" = "window-toggle-floating";                          # Плавающее окно
        "Mod+P" = "window-toggle-pinned";                            # Закрепить окно
        "Mod+W" = "column-toggle-tabbed";                            # Вкладки в колонке
        "Mod+O" = "overview-toggle";                                 # Обзор всех окон

        # ==========================================
        # 🖥️ РАБОЧИЕ СТОЛЫ (WORKSPACES)
        # ==========================================
        # Аргументы (номера) отделяются ПРОБЕЛОМ, а не двоеточием.
        "Mod+1" = "workspace-switch 1";
        "Mod+2" = "workspace-switch 2";
        "Mod+3" = "workspace-switch 3";
        "Mod+4" = "workspace-switch 4";
        "Mod+5" = "workspace-switch 5";
        "Mod+6" = "workspace-switch 6";
        "Mod+7" = "workspace-switch 7";
        "Mod+8" = "workspace-switch 8";
        "Mod+9" = "workspace-switch 9";

        # Перемещение окна на рабочий стол (без автоматического перехода)
        "Mod+Shift+1" = "window-move-to-workspace 1";
        "Mod+Shift+2" = "window-move-to-workspace 2";
        "Mod+Shift+3" = "window-move-to-workspace 3";
        "Mod+Shift+4" = "window-move-to-workspace 4";
        "Mod+Shift+5" = "window-move-to-workspace 5";
        "Mod+Shift+6" = "window-move-to-workspace 6";
        "Mod+Shift+7" = "window-move-to-workspace 7";
        "Mod+Shift+8" = "window-move-to-workspace 8";
        "Mod+Shift+9" = "window-move-to-workspace 9";

        # ==========================================
        # 🖱️ УПРАВЛЕНИЕ МЫШЬЮ
        # ==========================================
        "Mod+MouseMiddle" = "layout-scroll-drag";                    # Прокрутка макета
        "Mod+WheelUp" = "window-focus-left";                         # Фокус влево (колесо)
        "Mod+WheelDown" = "window-focus-right";                      # Фокус вправо (колесо)

        # ==========================================
        # 🔊 МУЛЬТИМЕДИА И ЯРКОСТЬ (NOCTALIA)
        # ==========================================
        # Для вызова IPC-команд Noctalia используем spawn с пробелами.
        "XF86AudioRaiseVolume" = { action = "spawn noctalia msg volume-up"; allow_when_locked = true; };
        "XF86AudioLowerVolume" = { action = "spawn noctalia msg volume-down"; allow_when_locked = true; };
        "XF86AudioMute" = { action = "spawn noctalia msg volume-mute"; allow_when_locked = true; repeat = false; };
        "XF86AudioPlay" = { action = "spawn noctalia msg media toggle"; allow_when_locked = true; repeat = false; };
        "XF86AudioNext" = { action = "spawn noctalia msg media next"; allow_when_locked = true; };
        "XF86AudioPrev" = { action = "spawn noctalia msg media previous"; allow_when_locked = true; };
        "XF86MonBrightnessUp" = { action = "spawn noctalia msg brightness-up"; allow_when_locked = true; };
        "XF86MonBrightnessDown" = { action = "spawn noctalia msg brightness-down"; allow_when_locked = true; };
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