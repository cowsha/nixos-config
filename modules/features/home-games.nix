{ pkgs, ... }:
{
  home.packages = with pkgs; [
    osu-lazer-bin
    (dwarf-fortress-packages.dwarf-fortress.override {
      enableDFHack = true;
      enableSoundSense = false;
      enableDwarfTherapist = false;
      enableLegendsBrowser = false;
      theme = null; # Стандартная ASCII-графика
    })
  ];
}