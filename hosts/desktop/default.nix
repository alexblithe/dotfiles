{ pkgs, config, ...}:

{
  networking.hostName = "house-of-wind";
  imports = [
    ../common
    ./disko.nix
    ../../modules/ai/llama-cpp.nix
    ../../modules/containerization
    ../../modules/desktop
    ../../modules/nvidia-power-limit
    ../../modules/openssh
    ../../modules/tailscale
    ../../modules/steam
    ../../modules/rustdesk
    ../../modules/moonlight
    # ../../modules/k3s-client
    ../../modules/xbox-controller
  ];

  hardware.enableRedistributableFirmware = true;
  hardware.firmware = [ pkgs.linux-firmware ];
  networking.networkmanager.enable = true;
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;
  home-manager.users.alex.home.stateVersion = "25.11";
  system.stateVersion = "25.11";

  # Make GPU have enough VRAM
  boot.initrd.kernelModules = [ "thunderbolt" ];
  boot.kernelParams = [
      "amd_iommu=on"
      "iommu=pt"
      "amdgpu.gttsize=126976"
      "ttm.pages_limit=32505856"
      "nvidia.NVreg_PreserveVideoMemoryAllocations=1"
      "nvidia.NVreg_TemporaryFilePath=/var/tmp"

  ];

  # Set CPU governor to performance
  powerManagement.cpuFreqGovernor = "performance";

  # GPU drivers
  services.xserver.videoDrivers = [ "nvidia" ];

  # ROCm support for AMD GPU
  # hardware.amdgpu.opencl.enable = true;
  # hardware.amdgpu.initrd.enable = true;
  hardware.graphics.enable = true;
  hardware.graphics.extraPackages = with pkgs; [
    rocmPackages.clr.icd
  ];
  hardware.nvidia-container-toolkit.enable = true;
  hardware.nvidia-container-toolkit.mount-nvidia-executables = true;


  # Force VA-API to use Mesa's radeonsi driver
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "radeonsi";
  };
  hardware.nvidia = {
    # Modesetting is required
    modesetting.enable = true;

    # Use the proprietary NVIDIA drivers
    open = false;

    # Enable the NVIDIA settings menu
    nvidiaSettings = true;

    # Select the appropriate driver version
    # Use "production" for stable, or specify a version
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    # Power limit for RTX 3090 (default 350W, set to 250W)
    powerLimit = {
      enable = false;
      watts = 250;
    };
    powerManagement.enable = true;
  };

  # CUDA + ROCm support
  environment.systemPackages = with pkgs; [
    cudaPackages.cudatoolkit
    cudaPackages.cudnn
    nvidia-container-toolkit
    # rocmPackages.rocm-smi
    # rocmPackages.clr
    # rustdesk-flutter
    # llama-cpp-full
    handbrake
    libdvdcss
    unsloth-desktop
    # (pkgs.callPackage ../../modules/unsloth { })
  ];

  # Allow Open WebUI (port 3000) on Tailscale only
  networking.firewall.interfaces."tailscale0".allowedTCPPorts = [ 3000 ];

  services.openssh.enable = true;

  services.ai-llama-server = {
   enable = false;
   package = pkgs.llama-cpp-full;
   host = "0.0.0.0";
   modelPresetFile = ../../modules/ai/model-files/desktop.ini;
  };

}
