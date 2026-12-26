{ inputs, ... }:
{
  imports = [ inputs.luciole.nixosModules.default ];

  programs.umbriel.enable = true;
  programs.luciole.enable = true;
  services.gvfs.enable = true;

  home-manager.sharedModules = [
    (
      { config, pkgs, ... }:
      {
        imports = [ inputs.umbriel.homeModules.default ];

        programs.umbriel.enable = true;
        programs.noctalia.enable = true;

        home.packages = [ pkgs.adw-gtk3 ];
        dconf.settings."org/gnome/desktop/interface".gtk-theme = "adw-gtk3-dark";

        xdg.configFile."umbriel".source =
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/opt/personalsandbox/flake/dots/umbriel";
      }
    )
  ];
}
