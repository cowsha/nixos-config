{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    legcord
    firefox
    btop
    wl-clipboard
    ripgrep
    fd
    ffmpegthumbnailer
    poppler
    libgsf
  ];
}
