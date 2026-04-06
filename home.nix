{ pkgs, username, ... }: {
  home.username = cowsha;
  home.homeDirectory = "/home/${username}";
  home.stateVersion = "24.11";

  # СИМЛИНК: связываем файл в папке конфига с ~/.config/niri/config.kdl
  # Теперь путь внутри ~/.config будет всегда верным
  xdg.configFile."niri/config.kdl".source = ./niri.kdl;

  # Позволяет Home Manager управлять самим собой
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
    ]
  };
}