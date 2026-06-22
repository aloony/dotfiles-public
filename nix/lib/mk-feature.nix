{
  lib,
  config,
  globals,
}: args @ {
  name,
  description ? "",
  ...
}: let
  rawExport = builtins.removeAttrs args ["name" "description"];
  sysExport = builtins.removeAttrs rawExport ["home"];
  homeExport = rawExport.home or {};
in {
  options.features.${name}.enable = lib.mkEnableOption description;

  config = lib.mkIf config.features.${name}.enable (
    sysExport
    // {
      home-manager.users.${globals.username} = {
        config,
        lib,
        pkgs,
        globals,
        ...
      }:
        homeExport;
    }
  );
}
