{ inputs, pkgs, ... }: {
  imports = [ inputs.stylix.nixosModules.stylix ];

  stylix = {
    enable = true;
    # Upstream Stylix master is still marked 26.11 while unstable is 27.05.
    enableReleaseChecks = false;
    autoEnable = true;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-hard.yaml";
    image = ../../assets/wallpaper.png;

  # Human to AI: we getting rid of stylix since its getting in a way, noctalia will do all the theming
  #  targets = {
  #    bat.enable = false;
  #    btop.enable = false;
  #    fish.enable = false;
  #    fzf.enable = false;
  #    gtk.enable = false;
  #    kitty.enable = false;
  #    neovim.enable = false;
  #    noctalia.enable = false;
  #    qt.enable = false;
  #    starship.enable = false;
  #  };

    cursor = {
      package = pkgs.capitaine-cursors;
      name = "capitaine-cursors";
      size = 24;
    };

    fonts = {
      monospace = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font";
      };
      serif = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font";
      };
      sansSerif = {
        package = pkgs.nerd-fonts.jetbrains-mono;
        name = "JetBrainsMono Nerd Font";
      };
      sizes = {
        applications = 12;
        terminal = 11;
      };
    };
  };
}
