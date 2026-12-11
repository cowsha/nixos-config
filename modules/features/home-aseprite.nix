# modules/features/home-aseprite.nix
{ pkgs, ... }:
let
  # 1. Тема Windows 95 (релизный .aseprite-extension)
  win95-theme = pkgs.fetchurl {
    url = "https://github.com/increpare/aseprite-win95-theme/releases/latest/download/windows-95.aseprite-extension";
    # Хеш будет известен после первой попытки сборки. Вставьте его сюда.
    sha256 = "";
  };

  # 2. Плагин TheMoldsmalPlugin (файл .aseprite-extension в репозитории)
  moldsmal-plugin = pkgs.fetchFromGitHub {
    owner = "SL0ANE";
    repo = "TheMoldsmalPlugin";
    rev = "main"; # или конкретный коммит
    sha256 = "";
  };

  # 3. Плагин AseWave (скрипт .lua)
  asewave-plugin = pkgs.fetchFromGitHub {
    owner = "Ondra09";
    repo = "AseWave";
    rev = "main";
    sha256 = "";
  };

  # 4. Плагин Perspective Tool (релизный .aseprite-extension) --странное перенаправление
  #perspective-tool = pkgs.fetchurl {
  #  url = "https://github.com/smeeo/aseprite-perspective-tool/releases/latest/download/PerspectiveTool.aseprite-extension";
  #  sha256 = "";
  #};

  # 5. Плагин FW_Templates (файл .aseprite-extension в репозитории)
  fw-templates = pkgs.fetchFromGitHub {
    owner = "HenryStrattonFW";
    repo = "FW_Templates";
    rev = "master";
    sha256 = "";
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

    # Плагин Perspective Tool
    "aseprite/extensions/PerspectiveTool.aseprite-extension".source = perspective-tool;

    # Плагин FW_Templates
    "aseprite/extensions/FW_Templates.aseprite-extension".source = "${fw-templates}/FW_Templates.aseprite-extension";

    # Плагин AseWave (это скрипт, а не расширение, кладём в папку скриптов)
    "aseprite/scripts/AseWave.lua".source = "${asewave-plugin}/AseWave.lua";
  };
}