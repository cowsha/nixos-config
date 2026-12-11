# modules/features/home-aseprite.nix
{ pkgs, ... }:
let
  # 1. Тема Aseprite 95
  aseprite-themes-repo = pkgs.fetchFromGitHub {
    owner = "thkwznk";
    repo = "aseprite-themes";
    rev = "main";
    sparseCheckout = [ "Aseprite 95" ];
    sha256 = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  # 2. Плагин TheMoldsmalPlugin (файл .aseprite-extension в репозитории)
  moldsmal-plugin = pkgs.fetchFromGitHub {
    owner = "SL0ANE";
    repo = "TheMoldsmalPlugin";
    rev = "main"; # или конкретный коммит
    sha256 = "sha256-9a8tEwdYLUSviZrUvBSJL4cwV8G4SIHc+dN7Eohs3a0=";
  };
in
{
  # Устанавливаем Aseprite
  home.packages = with pkgs; [ aseprite ];

  # Размещаем тему и расширения в правильных директориях
  xdg.configFile = {
    # Тема Windows 95
    "aseprite/themes/Windows-95.aseprite-extension".source = win95-theme;

    # Плагин TheMoldsmalPlugin
    "aseprite/extensions/moldsmal.aseprite-extension".source = "${moldsmal-plugin}/moldsmal.aseprite-extension";
  };
}