{
  delib,
  homeconfig,
  pkgs,
  ...
}:
delib.module {
  name = "xdg";

  options.xdg = with delib; {
    enable = boolOption false;
    projectHome = strOption "${homeconfig.home.homeDirectory}/Projects";
  };

  home.ifEnabled = {cfg, ...}: {
    home = {
      shellAliases = {
        o = "xdg-open";
      };
    };

    xdg = {
      enable = true;

      # set preferred applications
      mimeApps = {
        enable = true;
        defaultApplications = {
          "application/pdf" = "org.pwmt.zathura.desktop";
          "image/*" = "imv.desktop";
          "inode/directory" = "yazi.desktop";
          "text/html" = "firefox.desktop";
          "text/markdown" = "nvim.desktop";
          "text/plain" = "nvim.desktop";
          "video/*" = "mpv.desktop";
          # alias, not matched by the glob
          "video/x-matroska" = "mpv.desktop";
          "x-scheme-handler/http" = "firefox.desktop";
          "x-scheme-handler/https" = "firefox.desktop";
        };
      };

      # create default desktop directories
      userDirs = {
        enable = true;
        createDirectories = true;
        # inject XDG_*_DIR paths as session environment variables
        setSessionVariables = true;
        extraConfig = {
          PROJECTS = cfg.projectHome;
        };
      };
    };
  };

  nixos.ifEnabled = {
    # allow applications to request system resources
    xdg.portal = {
      enable = true;

      config.common.default = ["gtk"];

      extraPortals = [
        pkgs.xdg-desktop-portal-gtk
      ];
    };
  };
}
