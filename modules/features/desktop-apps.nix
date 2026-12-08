{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    legcord
    firefox
    btop
    ripgrep
    fd
  ];
}
