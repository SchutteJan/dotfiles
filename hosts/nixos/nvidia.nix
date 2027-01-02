# NVIDIA driver for the GeForce RTX 3060 Ti (GA104, PCI 10de:2486), the only GPU
# in this machine. See https://wiki.nixos.org/wiki/NVIDIA
{ config, ... }:

{
  # Also loads the driver for Wayland (GNOME); it is not specific to X11.
  services.xserver.videoDrivers = [ "nvidia" ];

  # OpenGL/Vulkan, with the 32-bit libraries Steam needs.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.nvidia = {
    # Built against boot.kernelPackages, so it follows the CachyOS kernel.
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    # The open kernel modules are recommended for Turing (RTX 20) and newer.
    open = true;

    # Required for Wayland.
    modesetting.enable = true;

    # Saves the whole VRAM on suspend instead of only the essentials, which
    # avoids graphical corruption after waking up.
    powerManagement.enable = true;

    # The nvidia-settings GUI.
    nvidiaSettings = true;
  };
}
