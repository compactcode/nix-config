{delib, ...}:
delib.module {
  # night light
  name = "services.hyprsunset";

  options.services.hyprsunset = with delib; {
    enable = boolOption false;
    dayTime = strOption "7:00";
    nightTime = strOption "19:30";
    temperature = intOption 3500;
    gamma = floatOption 0.8;
  };

  home.ifEnabled = {cfg, ...}: {
    services.hyprsunset = {
      enable = true;
      settings.profile = [
        {
          time = cfg.dayTime;
          identity = true;
        }
        {
          time = cfg.nightTime;
          inherit (cfg) temperature gamma;
        }
      ];
    };
  };
}
