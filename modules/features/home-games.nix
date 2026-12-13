{ pkgs, ... }:
{
  home.packages = with pkgs; [
    osu-lazer-bin
    (dwarf-fortress-packages.dwarf-fortress.override {
      enableDFHack = true;
      theme = null; # Стандартная ASCII-графика
    })
  ];
}