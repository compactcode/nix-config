{delib, ...}:
delib.module {
  # terminal emulator
  # docs: https://sw.kovidgoyal.net/kitty/
  # options: https://searchix.ovh/?query=programs.kitty
  name = "programs.kitty";

  options = delib.singleEnableOption false;

  home.ifEnabled = {
    programs.kitty = {
      enable = true;

      settings = {
        # allow using the alt key
        macos_option_as_alt = "both";
        # close when the last shell is closed
        macos_quit_when_last_window_closed = "yes";
      };
    };

    # automatic styling
    stylix.targets.kitty.enable = true;
  };
}
