# The same module for NixOS and Home Manager; they only differ in where packages go.
packagesPath:
{ config, lib, pkgs, ... }:

let
  cfg = config.programs.legacy-of-flan;
in
{
  options.programs.legacy-of-flan = {
    enable = lib.mkEnableOption "Legacy of Flan (2003), with Wine. The game itself is added afterwards, with `legacy-of-flan install`";

    gameFolder = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "$HOME/Games/LegacyOfFlan";
      description = "The folder the game and your progress are kept in. null means ~/.local/share/legacy-of-flan.";
    };

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../package.nix { inherit (cfg) gameFolder; };
      defaultText = lib.literalExpression "pkgs.callPackage ./package.nix { inherit (config.programs.legacy-of-flan) gameFolder; }";
      description = "The package with the launcher, the app menu entry and the icon.";
    };
  };

  config = lib.mkIf cfg.enable (lib.setAttrByPath packagesPath [ cfg.package ]);
}
