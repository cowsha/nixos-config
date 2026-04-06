{ pkgs, username, ... }: {
  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "24.11";
  programs.home-manager.enable = true;

  programs.bash = {
    enable = true;
    shellAliases = {
      nix-build-vm = "sudo nixos-rebuild switch --flake /home/${username}/.config#vm";
      nix-build-tp = "sudo nixos-rebuild switch --flake /home/${username}/.config#thinkpad";
      nix-switch-home = "nix run home-manager -- switch --flake /home/${username}/.config#${username}";
    };
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    plugins = with pkgs.vimPlugins; [
      gruvbox-material
      nerdtree
    ];
  };
  programs.swaylock = {
    enable = true;
    settings = {
      # Основные параметры
      daemonize = true;
      screenshots = true;
      clock = true;
      indicator = true;
      indicator-idle-visible = true;
      indicator-radius = 100;
      indicator-thickness = 3;
      indicator-caps-lock = true;
      fade-in = "0.4";

      # Эффекты
      effect-blur = "10x5";
      effect-vignette = "0.5:0.5";
      effect-compose = "color=000000aa";

      # Цветовая схема (в формате rrggbb[aa])
      ring-color = "00000000";
      inside-color = "00000000";
      line-color = "00000000";
      key-hl-color = "34bdebff";
      bs-hl-color = "ed8796ff";

      # Цвета состояний (используем сокращение -ver-)
      inside-clear-color = "00000000";
      inside-ver-color = "00000000";
      inside-wrong-color = "00000000";

      ring-clear-color = "00000000";
      ring-ver-color = "00000000";
      ring-wrong-color = "00000000";

      # Текст
      text-color = "8a8a8aff";
      text-clear-color = "f2d5cfff";
      text-ver-color = "8a8a8aff";
      text-wrong-color = "ed8796ff";
      text-ver-label = "VERIFYING";
      text-wrong-label = "DENIED";
      text-clear-label = "CLEAR";
    };
  };
}
