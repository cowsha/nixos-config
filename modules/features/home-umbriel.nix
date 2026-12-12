# modules/features/home-umbriel.nix
{ inputs, pkgs, ... }:
let
  screenshotArea = pkgs.writeShellScript "screenshot-area" ''
    geom="$(${pkgs.slurp}/bin/slurp)" || exit 0
    ${pkgs.grim}/bin/grim -g "$geom" - | ${pkgs.wl-clipboard}/bin/wl-copy
  '';

  screenshotFull = pkgs.writeShellScript "screenshot-full" ''
    ${pkgs.grim}/bin/grim - | ${pkgs.wl-clipboard}/bin/wl-copy
  '';
in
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
        "Mod+R" = { action = "spawn noctalia msg panel-toggle launcher"; repeat = false; };        # Лаунчер Noctalia
        "Mod+V" = { action = "spawn noctalia msg panel-toggle clipboard"; repeat = false; };       # Буффер обмена
        "Mod+N" = { action = "spawn noctalia msg panel-toggle notifications"; repeat = false; };
        "Mod+T" = { action = "spawn kitty"; repeat = false; };                                     # Терминал Kitty
        "Mod+E" = { action = "spawn thunar"; repeat = false; };                                    # Файловый менеджер
        "Mod+L" = { action = "spawn noctalia msg session lock"; repeat = false; };                 # Заблокировать экран
        "Mod+Escape" = { action = "session-quit"; repeat = false; };                               # Выход (с подтверждением)
        "Mod+Shift+Escape" = { action = "session-quit skip-confirmation"; repeat = false; };       # Выход (без подтверждения)
        "Mod+Shift+Slash" = { action = "cheatsheet-toggle"; repeat = false; };                     # Шпаргалка

        # ==========================================
        # 📸 СКРИНШОТЫ
        # ==========================================
        "Print" = { action = "spawn ${screenshotArea}"; repeat = false; };       # Область в буфер
        "Shift+Print" = { action = "spawn ${screenshotFull}"; repeat = false; }; # Весь экран в буфер

        # ==========================================
        # 🪟 ФОКУС ОКОН (НАВИГАЦИЯ)
        # ==========================================
        "Mod+F1" = "window-focus-next";                              # Следующее окно
        "Mod+Shift+F1" = "window-focus-last";                        # Предыдущее окно               
        "Mod+Left" = "window-focus-left";
        "Mod+Down" = "window-focus-down";
        "Mod+Up" = "window-focus-up";
        "Mod+Right" = "window-focus-right";                          # Фокус вправо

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
        "Mod+F" = { action = "window-toggle-fullscreen"; repeat = false; };                        # Полный экран

        # ==========================================
        # 📑 УПРАВЛЕНИЕ ОКНАМИ И ВКЛАДКАМИ
        # ==========================================
        "Mod+Q" = { action = "window-close"; repeat = false; };                                    # Закрыть окно
        "Mod+Shift+Q" = { action = "window-kill"; repeat = false; };                               # Убить процесс
        "Mod+P" = { action = "window-toggle-pinned"; repeat = false; };                            # Закрепить\открепить окно
        "Mod+W" = { action = "column-toggle-tabbed"; repeat = false; };                            # Вкладки в колонке
        "Mod+Tab" = { action = "overview-toggle"; repeat = false; };                               # Обзор всех окон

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
        "XF86AudioMicMute" = { action = "spawn noctalia msg mic-mute"; allow_when_locked = true; repeat = false; };
        "XF86AudioNext" = { action = "spawn noctalia msg media next"; allow_when_locked = true; };
        "XF86AudioPrev" = { action = "spawn noctalia msg media previous"; allow_when_locked = true; };
        "XF86AudioPlay" = { action = "spawn noctalia msg media toggle"; allow_when_locked = true; repeat = false; };
        "XF86AudioPause" = { action = "spawn noctalia msg media toggle"; allow_when_locked = true; repeat = false; };
        "Ctrl+XF86AudioRaiseVolume" = { action = "spawn noctalia msg media next"; allow_when_locked = true; };
        "Ctrl+XF86AudioLowerVolume" = { action = "spawn noctalia msg media previous"; allow_when_locked = true; };
        "XF86MonBrightnessUp" = { action = "spawn noctalia msg brightness-up"; allow_when_locked = true; };
        "XF86MonBrightnessDown" = { action = "spawn noctalia msg brightness-down"; allow_when_locked = true; };
      };
    };
  };
}