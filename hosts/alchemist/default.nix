# CPU: Apple M4 Pro
# GPU: Apple M4 Pro
# Motherboard: Apple Macbook Pro 14" 2024
{delib, ...}:
delib.host {
  name = "HFVV3R44VH-MBP-2411";

  rice = "catppuccin-mocha";
  system = "aarch64-darwin";

  home.home.stateVersion = "24.05";

  myconfig = {
    users.primary = {
      sshkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAqk2PNxkCN+aDkyff2MyVp0bJ+QJo52t094WfUP9rHA";
      signingkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAqk2PNxkCN+aDkyff2MyVp0bJ+QJo52t094WfUP9rHA";
    };

    programs._1password.sshKeys = [{vault = "Employee";}];

    # enable feature sets
    features = {
      cli.enable = true;
      darwin.enable = true;
      development.enable = true;
    };
  };

  darwin = {myconfig, ...}: {
    # enable touch id for sudo
    security.pam.services.sudo_local.touchIdAuth = true;

    system = {
      defaults = {
        dock = {
          # only show on hover
          autohide = true;
          # only pin these apps
          persistent-apps = [
            "/System/Applications/Mail.app"
          ];
        };
      };

      keyboard = {
        # allow remap
        enableKeyMapping = true;
        # remap capslock to control
        remapCapsLockToControl = true;
      };

      stateVersion = 5;

      primaryUser = myconfig.users.primary.id;
    };
  };
}
