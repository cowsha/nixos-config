# modules/features/home-aseprite.nix
{ pkgs, ... }:
let
  # 1. Тема Aseprite 95
  aseprite-95-repo = pkgs.fetchFromGitHub {
    owner = "thkwznk";
    repo = "aseprite-themes";
    rev = "refs/heads/main";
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
    "aseprite/extensions/aseprite-95" = {
      source = "${aseprite-95-repo}/Aseprite 95";
      recursive = true;
    };

    # Плагин TheMoldsmalPlugin
    "aseprite/extensions/moldsmal.aseprite-extension".source = "${moldsmal-plugin}/moldsmal.aseprite-extension";
  };
}