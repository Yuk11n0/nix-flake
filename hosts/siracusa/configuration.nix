{
  imports = [
    ./hardware-configuration.nix
    ../../modules/common.nix
    ../../modules/nvidia.nix
    ../../modules/umbriel.nix
    ../../modules/gaming.nix
  ];

  # Set once, when the machine is first installed. Do not bump it.
  system.stateVersion = "26.11";
}
