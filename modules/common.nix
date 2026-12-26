{
  config,
  pkgs,
  inputs,
  hostname,
  username,
  ...
}:
{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  # Boot
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
    efi.canTouchEfiVariables = true;
  };
  boot.supportedFilesystems = [ "ntfs" ];

  # Nix
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    trusted-users = [ "@wheel" ];
    # Prebuilt luciole.
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [ "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4=" ];
  };
  nix.channel.enable = false;
  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = [ (import ../pkgs) ];

  # nh wraps nixos-rebuild (`nh os switch`) and cleans up old generations.
  programs.nh = {
    enable = true;
    flake = "/home/${username}/opt/personalsandbox/flake";
    clean = {
      enable = true;
      extraArgs = "--keep-since 7d --keep 5";
    };
  };

  # Networking
  networking.hostName = hostname;
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;
  networking.firewall.checkReversePath = false; #TODO: Fully confirm needed

  boot.tmp.useTmpfs = true;

  # Locale
  time.timeZone = "America/Chicago";
  i18n.defaultLocale = "en_US.UTF-8";
  services.xserver.xkb.layout = "us";

  
  hardware.opentabletdriver.enable = true;

  # Audio
  security.rtkit.enable = true;
  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    extraConfig.pipewire."92-low-latency" = {
      "context.properties" = {
        "default.clock.rate" = 48000;
        "default.clock.quantum" = 128;
        "default.clock.min-quantum" = 128;
        "default.clock.max-quantum" = 128;
      };
    };

    extraConfig.pipewire-pulse."92-low-latency" = {
      "pulse.properties" = {
        "pulse.default.req" = "128/48000";
        "pulse.min.req" = "128/48000";
        "pulse.max.req" = "128/48000";
        "pulse.min.quantum" = "128/48000";
        "pulse.max.quantum" = "128/48000";
      };
      "stream.properties" = {
        "node.latency" = "128/48000";
        "resample.quality" = 1;
      };
    };
  };

  # Shell.
  programs.zsh = {
    enable = true;
    # env/zshrc runs compinit itself.
    enableGlobalCompInit = false;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
  };

  # User
  users.users.${username} = {
    isNormalUser = true;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit inputs; };
    users.${username} = {
      imports = [ ../home.nix ];
      home.stateVersion = config.system.stateVersion;
    };
  };

  # System packages
  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  programs._1password.enable = true;
  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "${username}" ];
  };

  environment.systemPackages = with pkgs; [
    ffmpeg
    wget
    nixd
    nixfmt
    clang-tools
    lua-language-server
    rust-analyzer
    gopls
    gcc
    tree-sitter
    firefox
    faugus-launcher
    git

    imv

    btop
    iperf3
    pciutils

    jq

    wireguard-tools

    claude-code
    foot
    tmux
    yazi
    eza
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.dejavu-sans-mono
  ];
}
