{ lib, pkgs, username, config, inputs, ... }:
let
  colors = config.lib.stylix.colors;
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

  gtk.gtk4.theme = lib.mkForce config.gtk.theme;

  stylix.enable = true;

  # Переменные окружения и пакеты
  home.sessionVariables = {
    XDG_CURRENT_DESKTOP = "umbriel";
    GTK_USE_PORTAL = "1";
  };

  programs.umbriel = {
    enable = true;
    settings = {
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
    extraPackages = [ pkgs.wl-clipboard pkgs.grim pkgs.slurp ];
    customPalettes.Stylix = {
      version = 2;
      dark = {
        primary = "#${colors.base0D}";
        on_primary = "#${colors.base00}";
        secondary = "#${colors.base0C}";
        on_secondary = "#${colors.base00}";
        tertiary = "#${colors.base0E}";
        on_tertiary = "#${colors.base00}";
        error = "#${colors.base08}";
        on_error = "#${colors.base00}";
        surface = "#${colors.base00}";
        on_surface = "#${colors.base05}";
        surface_container = "#${colors.base01}";
        on_surface_variant = "#${colors.base04}";
        outline_variant = "#${colors.base03}";
        shadow = "#${colors.base00}";
        hover = "#${colors.base02}";
        on_hover = "#${colors.base05}";
        terminal = {
          background = "#${colors.base00}";
          foreground = "#${colors.base05}";
          cursor = "#${colors.base05}";
          cursor_text = "#${colors.base00}";
          selection_bg = "#${colors.base02}";
          selection_fg = "#${colors.base05}";
          normal = {
            black = "#${colors.base00}";
            red = "#${colors.base08}";
            green = "#${colors.base0B}";
            yellow = "#${colors.base0A}";
            blue = "#${colors.base0D}";
            magenta = "#${colors.base0E}";
            cyan = "#${colors.base0C}";
            white = "#${colors.base05}";
          };
          bright = {
            black = "#${colors.base03}";
            red = "#${colors.base08}";
            green = "#${colors.base0B}";
            yellow = "#${colors.base0A}";
            blue = "#${colors.base0D}";
            magenta = "#${colors.base0E}";
            cyan = "#${colors.base0C}";
            white = "#${colors.base07}";
          };
        };
      };
    };
    settings = {
      theme = {
        mode = "dark";
        source = "custom";
        custom_palette = "Stylix";
      };
      wallpaper = {
        enabled = true;
        default.path = "${../../assets/wallpaper.png}";
      };
    };
  };

  # Иконки
  home.packages = with pkgs; [
    gruvbox-plus-icons
  ];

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
    withRuby = true;
    withPython3 = true;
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
