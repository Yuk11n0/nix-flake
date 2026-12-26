# Packages that aren't in nixpkgs, added to pkgs by an overlay (common.nix).
final: prev: {
  osu-lazer-tachyon = final.callPackage ./osu-lazer.nix { };
}
