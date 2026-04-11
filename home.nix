{ pkgs, username, config, ... }: 

let
  # Централизованные переменные оформления
  appearance = {

    gtkTheme = "gruvbox-dark"; 
    gtkPkg = pkgs.gruvbox-dark-gtk;

    iconTheme = "Gruvbox-Plus-Dark";
    iconPkg = pkgs.gruvbox-plus-icons;

    cursorTheme = "capitaine-cursors";
    cursorPkg = pkgs.capitaine-cursors;
    cursorSize = 24;
  };
in
{
  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "24.11";
  programs.home-manager.enable = true;

  # 1. Настройка GTK
  gtk = {
    enable = true;
    
    theme = {
      name = appearance.gtkTheme;
      package = appearance.gtkPkg;
    };
    
    iconTheme = {
      name = appearance.iconTheme;
      package = appearance.iconPkg;
    };

    cursorTheme = {
      name = appearance.cursorTheme;
      package = appearance.cursorPkg;
    };

    gtk4.theme = {
      name = appearance.gtkTheme;
      package = appearance.gtkPkg;
    };

    gtk3.extraConfig = {
      "gtk-theme-name" = appearance.gtkTheme;
      "gtk-icon-theme-name" = appearance.iconTheme;
      "gtk-cursor-theme-name" = appearance.cursorTheme;
      "gtk-cursor-theme-size" = appearance.cursorSize;
      "gtk-application-prefer-dark-theme" = 1;
    };

    gtk4.extraConfig = {
      Settings = ''
        gtk-theme-name=${appearance.gtkTheme}
        gtk-icon-theme-name=${appearance.iconTheme}
        gtk-cursor-theme-name=${appearance.cursorTheme}
        gtk-cursor-theme-size=${toString appearance.cursorSize}
        gtk-application-prefer-dark-theme=1
      '';
    };
  };

  # 2. Системный указатель курсора (для Niri и Wayland)
  home.pointerCursor = {
    gtk.enable = true;
    x11.enable = true;
    name = appearance.cursorTheme;
    package = appearance.cursorPkg;
    size = appearance.cursorSize;
  };

  # 3. База данных dconf (нужна порталам для Thunar)
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      gtk-theme = appearance.gtkTheme;
      icon-theme = appearance.iconTheme;
      cursor-theme = appearance.cursorTheme;
      cursor-size = appearance.cursorSize;
      color-scheme = "prefer-dark";
    };
    "org/gnome/desktop/wm/preferences" = {
      theme = appearance.gtkTheme;
    };
  };


  # 4. Принудительные симлинки (решение проблемы невидимости тем)
  home.file = {
    # Оставляем тему и иконки (они часто не видны без этого в Wayland)
    ".local/share/themes/${appearance.gtkTheme}".source = "${appearance.gtkPkg}/share/themes/${appearance.gtkTheme}";
    ".local/share/icons/${appearance.iconTheme}".source = "${appearance.iconPkg}/share/icons/${appearance.iconTheme}";
    # Стандартный указатель для курсора (этот файл HM сам не создает, оставляем)
    ".icons/default/index.theme".text = ''
      [Icon Theme]
      Inherits=${appearance.cursorTheme}
    '';
  };

  # 5. Переменные окружения
  home.sessionVariables = {
    XDG_CURRENT_DESKTOP = "niri";
    GTK_USE_PORTAL = "1";
    XCURSOR_THEME = appearance.cursorTheme;
    XCURSOR_SIZE = toString appearance.cursorSize;
    XCURSOR_PATH = "$HOME/.local/share/icons:/run/current-system/sw/share/icons:/etc/profiles/per-user/${username}/share/icons";
    GTK_THEME = appearance.gtkTheme;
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
