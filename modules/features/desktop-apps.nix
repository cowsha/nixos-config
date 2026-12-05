{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    nwg-look
    kitty
    neovim
    legcord
    firefox
    file-roller
    btop
    brightnessctl
    playerctl
    clipse
    wl-clipboard
    ripgrep
    fd
    pavucontrol
    cava
    grim
    slurp
    ffmpegthumbnailer
    poppler
    freetype
    libgsf
  ];

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
      thunar-vcs-plugin
    ];
  };
}
