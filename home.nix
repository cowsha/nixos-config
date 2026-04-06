{ pkgs, username, ... }: {
  home.username = username;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "24.11";
  programs.home-manager.enable = true;

  programs.bash = {
    enable = true;
    shellAliases = {
      nix-build-vm = "sudo nixos-rebuild switch --flake .#vm";
      nix-build-tp = "sudo nixos-rebuild switch --flake .#thinkpad";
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
    package = pkgs.swaylock-effects;
    settings = {
      screenshots = true;
      clock = true;
      indicator = true;
      indicator-radius = 100;
      indicator-thickness = 7;
      
      # Эффекты размытия
      effect-blur = "7x5";
      effect-vignette = "0.5:0.5";
      
      # Цвет
      ring-color = "bb00cc";
      key-hl-color = "880033";
      line-color = "00000000";
      inside-color = "00000088";
      separator-color = "00000000";
      verifying-color = "0000ff";
      wrong-color = "ff0000"; 
      text-verifying-color = "ffffff";
      text-wrong-color = "ffffff";

      font = "JetBrains Mono";
      fade-in = "0.2";
      
    };
  };
}
