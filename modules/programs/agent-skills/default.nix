{
  delib,
  inputs,
  ...
}:
delib.module {
  # declarative agent skill management
  name = "programs.agent-skills";

  options = delib.singleEnableOption false;

  home.always.imports = [inputs.agent-skills-nix.homeManagerModules.default];

  home.ifEnabled = {
    programs.agent-skills = {
      enable = true;

      sources = {
        local = {
          path = ./skills;
        };
        mattpocock-productivity = {
          path = inputs.mattpocock-skills;
          subdir = "skills/productivity";
          filter.nameRegex = "grilling|teach|handoff|writing-for-agents";
        };
        mattpocock-engineering = {
          path = inputs.mattpocock-skills;
          subdir = "skills/engineering";
          filter.nameRegex = "diagnosing-bugs|tdd|codebase-design|improve-codebase-architecture|prototype|research|wizard";
        };
      };

      skills.enable = [
        # local
        "pr-feedback"
        "pr-rebase"

        # mattpocock-productivity
        "grilling"
        "teach"
        "handoff"
        "writing-for-agents"

        # mattpocock-engineering
        "diagnosing-bugs"
        "tdd"
        "codebase-design"
        "improve-codebase-architecture"
        "prototype"
        "research"
        "wizard"
      ];

      targets = {
        claude.enable = true;
      };
    };
  };
}
