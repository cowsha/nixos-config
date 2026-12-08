{ inputs, pkgs, ... }: {
  imports = [ inputs.noctalia.nixosModules.default ];

  qt.enable = true;
  environment.systemPackages = [ pkgs.qt6Packages.qt6ct ];
  environment.variables.QT_QPA_PLATFORMTHEME = "qt6ct";

  programs.noctalia = {
    enable = true;
    recommendedServices.enable = true;
  };
}
