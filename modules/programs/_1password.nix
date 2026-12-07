{
  config,
  delib,
  lib,
  pkgs,
  ...
}:
delib.module {
  # password manager
  name = "programs._1password";

  options.programs._1password = with delib; {
    enable = boolOption false;
    # keys the ssh agent loads: https://developer.1password.com/docs/ssh/agent/config
    sshKeys = listOfOption attrs [
      {
        item = "authentication-key";
        vault = "Personal";
      }
      {
        item = "signing-key";
        vault = "Development";
      }
    ];
  };

  darwin.ifEnabled = {
    homebrew = {
      casks = [
        "1password"
      ];
    };

    programs = {
      # password manager cli
      _1password.enable = true;
    };

    # 1password replaces the browser password manager and its breach checks
    system.defaults.CustomUserPreferences = let
      policies = {
        PasswordManagerEnabled = false;
        PasswordLeakDetectionEnabled = false;
      };
    in {
      "com.google.Chrome" = policies;
      "org.chromium.Chromium" = policies;
    };
  };

  nixos.ifEnabled = {myconfig, ...}: {
    programs = {
      # password manager cli
      _1password.enable = true;

      # password manager gui
      _1password-gui = {
        enable = true;
        polkitPolicyOwners = [myconfig.users.primary.id];
      };

      # 1password replaces the browser password manager and its breach checks
      chromium.extraOpts = {
        PasswordManagerEnabled = false;
        PasswordLeakDetectionEnabled = false;
      };
    };

    systemd = {
      user.services = {
        # start 1password so the daemon is available
        _1password = {
          description = "1password";
          wantedBy = ["graphical-session.target"];
          wants = ["graphical-session.target"];
          after = ["graphical-session.target"];
          serviceConfig = {
            Type = "simple";
            ExecStart = "${lib.getExe' config.programs._1password-gui.package "1password"} --silent";
          };
        };
      };
    };
  };

  home.ifEnabled = {
    cfg,
    myconfig,
    ...
  }: let
    # 1password agent socket
    sock =
      if pkgs.stdenv.hostPlatform.isDarwin
      then "$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
      else "$HOME/.1password/agent.sock";
  in {
    xdg.configFile."1Password/ssh/agent.toml".source = (pkgs.formats.toml {}).generate "agent.toml" {
      ssh-keys = cfg.sshKeys;
    };

    # point ssh-add and friends at 1password
    sshAuthSock = {
      enable = true;
      initialization.bash = ''export SSH_AUTH_SOCK="${sock}"'';
      systemd.socketProviderUnit = "_1password.service";
    };

    programs = {
      # sign commits and tags with an ssh key
      git.signing = {
        format = "ssh";
        key = myconfig.users.primary.signingkey;
        signByDefault = true;
        signer =
          if pkgs.stdenv.hostPlatform.isDarwin
          then "/Applications/1Password.app/Contents/MacOS/op-ssh-sign"
          else lib.getExe' config.programs._1password-gui.package "op-ssh-sign";
        allowedSigners = "* ${myconfig.users.primary.signingkey}";
      };

      ssh = {
        enable = true;
        # for gui apps that never see SSH_AUTH_SOCK
        settings."*".IdentityAgent = ''"${lib.replaceStrings ["$HOME"] ["~"] sock}"'';
      };
    };
  };
}
