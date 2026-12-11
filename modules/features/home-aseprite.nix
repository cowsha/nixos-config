# modules/features/home-aseprite.nix
{ pkgs, ... }:
let
  # 1. Тема Windows 95 (релизный .aseprite-extension)
  win95-theme = pkgs.fetchurl {
    url = "https://github.com/increpare/aseprite-win95-theme/releases/latest/download/windows-95.aseprite-extension";
    # Хеш будет известен после первой попытки сборки. Вставьте его сюда.
    sha256 = "sha256-1b5EQDGsrqGf70G8y21Jg6VMR65bl+ER1nnn2VlSGxA=";
  };

  # 2. Плагин TheMoldsmalPlugin (файл .aseprite-extension в репозитории)
  moldsmal-plugin = pkgs.fetchFromGitHub {
    owner = "SL0ANE";
    repo = "TheMoldsmalPlugin";
    rev = "main"; # или конкретный коммит
    sha256 = "sha256-tOlY3MJLdRG9uDONIIRebtL3ac1RJu6uaCsBLFFfaLI=";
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