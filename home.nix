{ pkgs, username, config, ... }: 

let
  gtkTheme = "Gruvbox-Dark-B";
  iconTheme = "Gruvbox-Plus-Dark";
  cursorTheme = "Capitaine Cursors";
  cursorSize = 24;
in

{
  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "24.11";
  programs.home-manager.enable = true;

  # Применяем переменные в настройках GTK
  gtk = {
    enable = true;
    gtk4.theme = {
      name = gtkTheme;
      package = pkgs.gruvbox-dark-gtk;
    };
    theme = {
      name = gtkTheme;
      package = pkgs.gruvbox-dark-gtk;
    };
    iconTheme = {
      name = iconTheme;
      package = pkgs.gruvbox-plus-icons;
    };
    cursorTheme = {
      name = cursorTheme;
      package = pkgs.capitaine-cursors;
    };
  };

  # Применяем переменные для курсора
  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    name = cursorTheme;
    package = pkgs.capitaine-cursors;
    size = cursorSize;
  };

  # Применяем переменные в dconf (для порталов и софта)
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = gtkTheme;
      icon-theme = iconTheme;
      cursor-theme = cursorTheme;
      cursor-size = cursorSize;
    };
  };

  # Применяем переменные в сессионных переменных
  home.sessionVariables = {
    GTK_THEME = gtkTheme;
    XCURSOR_THEME = cursorTheme;
    XCURSOR_SIZE = toString cursorSize; # Превращаем число в строку для среды
  };

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -g fish_transient_prompt 1
    '';

    shellAliases = {
      nix-build-vm = "sudo nixos-rebuild switch --flake /home/${username}/.config#vm";
      nix-build-tp = "sudo nixos-rebuild switch --flake /home/${username}/.config#thinkpad";
      nix-switch-home = "nix run home-manager -- switch --flake /home/${username}/.config#${username}";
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
  programs.starship = {
  enable = true;
  enableFishIntegration = true;
  settings = {
    format = "$os$custom$git_branch$git_status$fill$status$line_break$character";

    status = {
      disabled = false;
      success_symbol = "[░](fg:#33AB79)[  ](bg:#33AB79 fg:#FFFFFF)";
      symbol = "[░](fg:#C23A5C)[  ](bg:#C23A5C fg:#FFFFFF)";
      format = "$symbol";
    };

    os = {
      disabled = false;
      format = "[$symbol](bg:#ffffff fg:#5277C3)";
      symbols.NixOS = "  ";
    };

    custom = {
      dir_no_git = {
        when = "! git rev-parse --is-inside-work-tree 2>/dev/null";
        command = "echo \"$PWD\" | sed \"s|^$HOME|~|\"";
        format = "[░](bg:#5277C3 fg:#ffffff)[ $output ](bg:#3465A4 fg:white)[░](fg:#5277C3)";
      };
      dir_git = {
        when = "git rev-parse --is-inside-work-tree 2>/dev/null";
        command = "echo \"$PWD\" | sed \"s|^$HOME|~|\"";
        format = "[░](bg:#5277C3 fg:#ffffff)[ $output ](bg:#3465A4 fg:white)";
      };
    };

    git_branch = {
      format = "[░](fg:#5277C3 bg:#D4B34C)[  $branch ](bg:#D4B34C fg:#000000)";
    };

    git_status = {
      format = "[($all_status$ahead_behind)](bg:#D4B34C fg:#000000)[░](fg:#D4B34C)";
    };

    fill = {
      symbol = "░";
      style = "fg:#444444";
    };

    character = {
      success_symbol = "[❯](white) ";
      error_symbol = "[❯](white) ";
    };
  };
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
