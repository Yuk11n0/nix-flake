{ pkgs, ... }:
{
  programs.gamemode.enable = true;
  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };

  # Run AppImages directly (osu!lazer self-updates as one). appimage-run
  # unpacks them into a sandbox with a normal Linux file layout; osu! needs icu.
  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override { extraPkgs = p: [ p.icu ]; };
  };

  environment.systemPackages = [ pkgs.osu-lazer-tachyon ];
}
