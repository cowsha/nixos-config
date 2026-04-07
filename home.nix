{ pkgs, username, ... }: {
  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "24.11";
  programs.home-manager.enable = true;

  programs.fish = {
    enable = true;
    shellAliases = {
      nix-build-vm = "sudo nixos-rebuild switch --flake /home/${username}/.config#vm";
      nix-build-tp = "sudo nixos-rebuild switch --flake /home/${username}/.config#thinkpad";
      nix-switch-home = "nix run home-manager -- switch --flake /home/${username}/.config#${username}";
    };
    plugins = [
      { name = "tide"; src = pkgs.fishPlugins.tide.src; }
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
    ];
  };
  # Актуальные замены утилит
  programs.bat.enable = true;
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
