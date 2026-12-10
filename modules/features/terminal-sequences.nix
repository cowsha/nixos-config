# modules/features/terminal-sequences.nix
{ pkgs, config, ... }:

let
  # Путь, куда Noctalia будет генерировать файл с escape-последовательностями
  terminalSequencesFile = "${config.xdg.cacheHome}/terminal-sequences";

  # Скрипт, который применяет сгенерированные цвета ко всем открытым TTY
  applyTerminalColors = pkgs.writeShellScript "apply-terminal-colors" ''
    if [ -f ${terminalSequencesFile} ]; then
      # Отправляем escape-последовательности во все активные псевдотерминалы
      tee /dev/pts/[0-9]* < ${terminalSequencesFile} > /dev/null 2>&1 || true
    fi
  '';
in
{
  # Настройка шаблона в Noctalia
  programs.noctalia.settings.theme.templates.user.terminal-sequences = {
    # Файл-шаблон с escape-последовательностями (официальный рецепт)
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
    # Команда, которая выполнится сразу после генерации файла
    post_hook = "chmod +x ${terminalSequencesFile} && ${applyTerminalColors}";
  };

  # Systemd-сервис для применения цветов при загрузке системы
  systemd.user.services.terminal-colors = {
    description = "Apply Noctalia terminal colors to TTY";
    wantedBy = [ "default.target" ];
    after = [ "noctalia.service" ]; # Ждем, пока Noctalia сгенерирует цвета
    serviceConfig = {
      Type = "oneshot";
      ExecStart = applyTerminalColors;
    };
  };
}