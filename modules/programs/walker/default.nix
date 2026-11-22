{
  delib,
  homeconfig,
  pkgs,
  ...
}:
delib.module {
  # application launcher
  name = "programs.walker";

  options = delib.singleEnableOption false;

  home.ifEnabled = {
    services.walker = {
      enable = true;
      systemd.enable = true;
    };

    # nixpkgs build ships all provider plugins
    services.elephant.enable = true;

    xdg.configFile."elephant/bookmarks.toml".source = (pkgs.formats.toml {}).generate "bookmarks.toml" {
      location = "${homeconfig.xdg.dataHome}/elephant";
      categories = [
        {
          name = "nixos";
          prefix = "n:";
        }
        {
          name = "personal";
          prefix = "p:";
        }
        {
          name = "zepto";
          prefix = "z:";
        }
      ];
      browsers = [
        {
          name = "firefox";
          command = "hyprctl dispatch \"hl.dsp.focus({ window = 'class:firefox' })\"; systemd-run --user --scope firefox";
        }
      ];
    };

    xdg.dataFile."walker/project.sh" = {
      executable = true;
      source = ./scripts/project.sh;
    };
  };
}
