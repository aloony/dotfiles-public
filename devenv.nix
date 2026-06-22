{pkgs, ...}: {
  packages = with pkgs; [
    python3Packages.qtile
  ];
}
