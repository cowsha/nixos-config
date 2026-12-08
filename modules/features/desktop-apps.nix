{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    legcord
    firefox
    file-roller
    btop
    wl-clipboard
    ripgrep
    fd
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
