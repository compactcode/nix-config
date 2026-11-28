# CPU: Intel Core i7-8565U
# GPU: Nvidia Quadro P520
# Motherboard: ThinkPad P43s
{
  delib,
  inputs,
  ...
}:
delib.host {
  name = "prophet";

  rice = "catppuccin-mocha";
  system = "x86_64-linux";

  myconfig = {
    disko = {
      enable = true;
      device = "/dev/disk/by-id/nvme-KXG6AZNV512G_TOSHIBA_79CS12AKTYSQ";
    };

    hardware.bluetooth.enable = true;

    programs.hyprlock.fingerprint.enable = true;

    # enable feature sets
    features = {
      development.enable = true;
      cli.enable = true;
      hyprland.enable = true;
    };

    services = {
      nfs = {
        enable = true;
        # personal documents stay unreachable until mounted by hand
        automount = false;
        shares.documents.enable = true;
      };
      tlp.enable = true;
      # trial screen sleep again
      hypridle.idle.enable = true;
    };
  };

  home.home.stateVersion = "24.05";

  nixos = {
    imports = [
      # configure intel cpu
      inputs.nixos-hardware.nixosModules.common-cpu-intel
      # configure intel gpu
      inputs.nixos-hardware.nixosModules.common-gpu-intel
      # configure ssd
      inputs.nixos-hardware.nixosModules.common-pc-ssd
      # disable nvidia gpu (to save power)
      inputs.nixos-hardware.nixosModules.common-gpu-nvidia-disable
    ];

    # modern scheduling for better efficiency
    boot.kernelParams = ["i915.enable_guc=2"];

    hardware = {
      # use newer encoding/decoding driver
      intelgpu.vaapiDriver = "intel-media-driver";
      # enable gpu acceleration
      graphics = {
        enable = true;
        enable32Bit = true;
      };
    };

    # fingerprint scanner
    services.fprintd.enable = true;

    networking.hostName = "prophet";

    system.stateVersion = "24.05";
  };
}
