{ pkgs, pkgs-unstable, inputs, ... }:

{
  imports = [ inputs.nyx.nixosModules.default ];

  environment.systemPackages = with pkgs; [
    wget
    curl
    pciutils
    asusctl
    os-prober
    xwayland-satellite
    (heroic.override {
      extraPkgs = p: with p; [
       wineWow64Packages.stagingFull   
       gamescope gamemode mangohud
     ];
   })
  ];

  services.flatpak.enable = true;
  services.udisks2.enable = true;
  services.openssh.enable = true;

  services.sunshine = {
    enable = true;
    autoStart = false;
    openFirewall = true;
    capSysAdmin = true;  
  };

  networking.networkmanager.enable = true;
  networking.firewall.enable = false;

  programs.nyx = {
    enable = true;
    package = inputs.nyx.packages.${pkgs.stdenv.hostPlatform.system}.nyx.overrideAttrs (old: {
      buildInputs = (old.buildInputs or [ ]) ++ [ pkgs.aws-lc ];
    });
    service = {
      enable = true;
      user = "wuuixm";
    };
  };

  programs.steam.enable = true;

  virtualisation.docker = {
    enable = true;
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  hardware.nvidia-container-toolkit.enable = true;
  
}
