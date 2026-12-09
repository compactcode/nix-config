{
  delib,
  homeconfig,
  ...
}:
delib.module {
  # terminal-native agent multiplexer
  # docs: https://herdr.dev/docs/configuration/
  name = "programs.herdr";

  options = delib.singleEnableOption false;

  home.ifEnabled = let
    to = "${homeconfig.xdg.configHome}/herdr/scripts/herdr-tab-open.sh";
    # focus-or-create a tab by title, running cmd when it is created
    tabKey = key: label: cmd: {
      inherit key;
      type = "shell";
      command = "${to} ${label}" + (if cmd == "" then "" else " ${cmd}");
    };
  in {
    # package defaults to pkgs.herdr from nixpkgs
    programs.herdr = {
      enable = true;
      settings = {
        onboarding = false;
        keys.workspace_picker = "alt+w";
        keys.goto = "alt+f";
        keys.command = [
          (tabKey "alt+e" "editor" "nvim")
          (tabKey "alt+g" "git" "lazygit")
          (tabKey "alt+l" "logs" "")
          (tabKey "alt+p" "processes" "devenv up")
          (tabKey "alt+s" "shell" "")
          (tabKey "alt+a" "ai" "claude-gh")
          # zoxide/fzf project picker → focus-or-create its workspace
          {
            key = "alt+n";
            type = "pane";
            command = "${homeconfig.xdg.configHome}/herdr/scripts/herdr-pick.sh";
          }
          {
            key = "alt+d";
            type = "shell";
            command = "${homeconfig.xdg.configHome}/herdr/scripts/herdr-next-done.sh";
          }
        ];
      };
    };

    # agent skill for controlling herdr, matched to the installed version
    programs.agent-skills = {
      sources.herdr = {
        path = homeconfig.programs.herdr.package.src;
        subdir = "skills";
      };
      skills.enable = ["herdr"];
    };

    # read-only commands claude can run without asking
    programs.claude-code.settings.permissions.allow = [
      "Bash(herdr agent get:*)"
      "Bash(herdr agent list:*)"
      "Bash(herdr agent read:*)"
      "Bash(herdr pane current:*)"
      "Bash(herdr pane layout:*)"
      "Bash(herdr pane list:*)"
      "Bash(herdr pane read:*)"
      "Bash(herdr status:*)"
      "Bash(herdr tab list:*)"
      "Bash(herdr workspace list:*)"
    ];

    home.shellAliases = {
      # attach to herdr, or pick a project to start in
      h = "${homeconfig.xdg.configHome}/herdr/scripts/herdr-attach.sh";
    };

    # attach, or pick a project and start herdr in it
    xdg.configFile."herdr/scripts/herdr-attach.sh" = {
      executable = true;
      source = ./scripts/herdr-attach.sh;
    };

    # zoxide/fzf project chooser, prints the picked dir
    xdg.configFile."herdr/scripts/herdr-choose-project.sh" = {
      executable = true;
      source = ./scripts/herdr-choose-project.sh;
    };

    # start the server, then focus-or-create the workspace for a dir
    xdg.configFile."herdr/scripts/herdr-open.sh" = {
      executable = true;
      source = ./scripts/herdr-open.sh;
    };

    # zoxide/fzf project picker → focus-or-create its workspace
    xdg.configFile."herdr/scripts/herdr-pick.sh" = {
      executable = true;
      source = ./scripts/herdr-pick.sh;
    };

    # focus the done agent that finished first
    xdg.configFile."herdr/scripts/herdr-next-done.sh" = {
      executable = true;
      source = ./scripts/herdr-next-done.sh;
    };

    # seed a workspace (basic or devenv, auto-detected)
    xdg.configFile."herdr/scripts/herdr-seed.sh" = {
      executable = true;
      source = ./scripts/herdr-seed.sh;
    };

    # focus or create a tab by title
    xdg.configFile."herdr/scripts/herdr-tab-open.sh" = {
      executable = true;
      source = ./scripts/herdr-tab-open.sh;
    };
  };
}
