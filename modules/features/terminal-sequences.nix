# modules/features/terminal-sequences.nix
{ pkgs, config, ... }:

let
  # Путь к файлу с цветами в кэше пользователя
  terminalSequencesFile = "${config.home.homeDirectory}/.cache/terminal-sequences";
  
  # Имя текущего пользователя (берется из конфигурации Home Manager)
  username = config.home.username;

  # Безопасный скрипт для применения цветов от root
  applyTerminalColors = pkgs.writeShellScript "apply-terminal-colors" ''
    FILE="${terminalSequencesFile}"
    USER="${username}"

    # 1. Проверяем, что файл существует и является ОБЫЧНЫМ файлом (не симлинком)
    if [ -f "$FILE" ] && [ ! -L "$FILE" ]; then
      # 2. Проверяем, что владелец файла - наш пользователь
      OWNER=$(stat -c %U "$FILE")
      if [ "$OWNER" = "$USER" ]; then
        # 3. Применяем цвета ко всем виртуальным консолям (tty1-tty6)
        for tty in /dev/tty[1-6]; do
          cat "$FILE" > "$tty" 2>/dev/null || true
        done
      fi
    fi
  '';
in
{
  # Настройка шаблона в Noctalia
  programs.noctalia.settings.theme.templates.user.terminal-sequences = {
    # Файл-шаблон с escape-последовательностями
    input_path = pkgs.writeText "terminal-sequences-template" ''
      #!/usr/bin/env bash
      printf '\033]10;{{colors.terminal_foreground.default.hex}}\007'
      printf '\033]11;{{colors.terminal_background.default.hex}}\007'
      printf '\033]4;0;{{colors.terminal_normal_black.default.hex}}\007'
      printf '\033]4;1;{{colors.terminal_normal_red.default.hex}}\007'
      printf '\033]4;2;{{colors.terminal_normal_green.default.hex}}\007'
      printf '\033]4;3;{{colors.terminal_normal_yellow.default.hex}}\007'
      printf '\033]4;4;{{colors.terminal_normal_blue.default.hex}}\007'
      printf '\033]4;5;{{colors.terminal_normal_magenta.default.hex}}\007'
      printf '\033]4;6;{{colors.terminal_normal_cyan.default.hex}}\007'
      printf '\033]4;7;{{colors.terminal_normal_white.default.hex}}\007'
      printf '\033]4;8;{{colors.terminal_bright_black.default.hex}}\007'
      printf '\033]4;9;{{colors.terminal_bright_red.default.hex}}\007'
      printf '\033]4;10;{{colors.terminal_bright_green.default.hex}}\007'
      printf '\033]4;11;{{colors.terminal_bright_yellow.default.hex}}\007'
      printf '\033]4;12;{{colors.terminal_bright_blue.default.hex}}\007'
      printf '\033]4;13;{{colors.terminal_bright_magenta.default.hex}}\007'
      printf '\033]4;14;{{colors.terminal_bright_cyan.default.hex}}\007'
      printf '\033]4;15;{{colors.terminal_bright_white.default.hex}}\007'
    '';
    
    # Файл, куда Noctalia запишет результат
    output_path = terminalSequencesFile;
  };

  # Системный сервис, который применяет цвета при загрузке
  systemd.services.terminal-colors = {
    description = "Apply Noctalia terminal colors to TTY";
    wantedBy = [ "multi-user.target" ];
    # Ждем инициализации TTY и стартуем строго до greetd
    after = [ "dev-tty1.device" "dev-tty2.device" "dev-tty3.device" "dev-tty4.device" "dev-tty5.device" "dev-tty6.device" ];
    before = [ "greetd.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = applyTerminalColors;
    };
  };
}