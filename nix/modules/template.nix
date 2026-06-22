{config, lib, pkgs, globals, ...}:
let
  mkFeature = import ../lib/mk-feature.nix { inherit lib config globals; };
in
mkFeature {
  name = "_";
  description = "_";
  ...  
}


