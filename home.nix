{
  pkgs,
  config,
  lib,
  inputs,
  ...
}:
let
  flake = "${config.home.homeDirectory}/opt/personalsandbox/flake";
  link = path: config.lib.file.mkOutOfStoreSymlink "${flake}/${path}";
  linkDots =
    names:
    lib.genAttrs names (name: {
      source = link "dots/${name}";
    });
in
{
  imports = [ inputs.nixcord.homeModules.nixcord ];

  home.file.".zshrc".source = link "env/zshrc";
  home.file.".zprofile".source = link "env/zprofile";

  xdg.configFile = linkDots [
    "foot"
    "tmux"
    "yazi"
  ];

  xdg = {
    enable = true;
    userDirs = {
      enable = true;
      createDirectories = false;
      desktop = "${config.home.homeDirectory}/desktop";
      download = "${config.home.homeDirectory}/downloads";
      documents = "${config.home.homeDirectory}/documents";
    };
  };

  programs.nixcord = {
    enable = true;
    discord.electron = {
      enable = true;
      clientMod = "vencord";
    };
    config = {
      plugins = {
        fakeNitro.enable = true;
        characterCounter.enable = true;
        clearUrls.enable = true;
        experiments.enable = true;
        fixImagesQuality.enable = true;
        fixSpotifyEmbeds.enable = true;
        forceOwnerCrown.enable = true;
        gameActivityToggle.enable = true;
        imageZoom.enable = true;
        memberCount.enable = true;
        readAllNotificationsButton.enable = true;
        reverseImageSearch.enable = true;
        shikiCodeblocks.enable = true;
        showHiddenChannels.enable = true;
        translate.enable = true;
        voiceMessages.enable = true;
      };
    };
  };

  #Disabled for now
  services.jellyfin-mpv-shim = {
    enable = false;
    mpvConfig = {
      profile = "high-quality";
      vo = "gpu-next";
      hwdec = "auto";
      target-colorspace-hint = "yes";
      target-colorspace-hint-mode = "source";
    };
    settings.enable_gui = false;
  };

  programs.home-manager.enable = true;

  programs.mpv = {
    enable = true;

    package = pkgs.mpv.override {
      mpv-unwrapped = pkgs.mpv-unwrapped.override {
        waylandSupport = true;
      };
      scripts = with pkgs.mpvScripts; [
        uosc
        sponsorblock
        thumbfast
      ];
    };

    config = {
      keep-open = "yes";
      profile = "high-quality";
      vo = "gpu-next";
      hwdec = "auto";
      target-colorspace-hint = "yes";
      target-colorspace-hint-mode = "source";
      ytdl-format = "bestvideo+bestaudio";
      ao = "pulse";
      volume = 65;
      osc = "no";
    };
  };

}
