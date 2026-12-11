# modules/features/home-umbriel.nix
{ inputs, ... }:
{
  # Импортируем пользовательский модуль Umbriel для Home Manager
  imports = [ inputs.umbriel.homeModules.default ];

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
        "Mod+R" = "spawn noctalia msg panel-toggle launcher";        # Лаунчер Noctalia
        "Mod+Return" = "spawn kitty";                                # Терминал Kitty
        "Mod+Escape" = "session-quit";                               # Выход (с подтверждением)
        "Mod+Shift+Escape" = "session-quit skip-confirmation";       # Выход (без подтверждения)
        "Mod+Shift+Slash" = "cheatsheet-toggle";                     # Шпаргалка

        # ==========================================
        # 🪟 ФОКУС ОКОН (НАВИГАЦИЯ)
        # ==========================================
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
        "Mod+Ctrl+R" = "window-cycle-primary-extent";                # Ширина колонки (Перенесено с Mod+R)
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
        "Mod+1" = "workspace-switch 1";
        "Mod+2" = "workspace-switch 2";
        "Mod+3" = "workspace-switch 3";
        "Mod+4" = "workspace-switch 4";
        "Mod+5" = "workspace-switch 5";
        "Mod+6" = "workspace-switch 6";
        "Mod+7" = "workspace-switch 7";
        "Mod+8" = "workspace-switch 8";
        "Mod+9" = "workspace-switch 9";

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
}