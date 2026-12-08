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
  home.stateVersion = "24.11";

  stylix.enable = true;

  gtk = {
    enable = true;
    font = {
      package = config.stylix.fonts.sansSerif.package;
      name = config.stylix.fonts.sansSerif.name;
      size = config.stylix.fonts.sizes.applications;
    };
    iconTheme = {
      package = pkgs.gruvbox-plus-icons;
      name = "Gruvbox-Plus-Dark";
    };
  };

  home.pointerCursor = {
    package = config.stylix.cursor.package;
    name = config.stylix.cursor.name;
    size = config.stylix.cursor.size;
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
        "Mod+Return" = "spawn kitty";
        "Mod+Q" = "window-close";
        "Mod+R" = "spawn noctalia msg panel-toggle launcher";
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
