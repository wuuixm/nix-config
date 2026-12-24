{ config, pkgs, ... }:

{
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.asusd.enable = true;
  services.supergfxd.enable = true;

  systemd.tmpfiles.rules = [
  "d /etc/asusd 0755 root root -"
  ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = true;
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      nvidiaBusId = "PCI:1:0:0";
      amdgpuBusId = "PCI:102:0:0";
    };
  };

  hardware.bluetooth.enable = true;

  services.udev.extraRules = ''
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ENV{HID_NAME}=="RK AS68*", MODE="0660", GROUP="users", TAG+="uaccess"
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{modalias}=="hid:b0005g0001v0000000Ep00003412", MODE="0660", GROUP="users", TAG+="uaccess"
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{modalias}=="hid:b0003g0001v0000258Ap0000027A", MODE="0660", GROUP="users", TAG+="uaccess"

    KERNEL=="ttyUSB*|ttyACM*", SUBSYSTEM=="tty", MODE="0660", GROUP="users", TAG+="uaccess"
    SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="303a|0483|1a86|10c4|0403|2e8a|2341", MODE="0660", GROUP="users", TAG+="uaccess"
  '';

  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
}
