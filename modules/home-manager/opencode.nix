{ config, lib, pkgs, ... }:

let
  knowledgeBase = "${config.home.homeDirectory}/knowledge-base";
  agentPetsVersion = "0.1.1";
  agentPetsScale = config.programs.opencode.agentPets.scale;
  agentPets = pkgs.fetchzip {
    name = "agent-pets-opencode-${agentPetsVersion}";
    url = "https://registry.npmjs.org/@agent-pets/opencode/-/opencode-${agentPetsVersion}.tgz";
    hash = "sha256-XDpcIAHvNP47YtqHiK6EDQdOQnw8q5Uen2YLBk/9q88=";
  };
in
{
  options.programs.opencode.agentPets.scale = lib.mkOption {
    type = lib.types.ints.between 1 4;
    default = 1;
    example = 2;
    description = "Size multiplier for Agent Pets (5 columns by 2 rows at 1×).";
  };

  config.programs.opencode = {
    enable = true;
    package = null; # Installed in the host's system profile.
    settings = {
      permissions = [
        { action = "*"; resource = "*"; effect = "allow"; }
      ];

      # OpenCode reads these at runtime, so edits to the notes need no rebuild.
      instructions = [
        "${knowledgeBase}/README.md"
        "${knowledgeBase}/people-and-conventions.md"
      ];
      references.knowledge-base = {
        path = knowledgeBase;
        description = "Use the README index to read topic notes relevant to the request. For shell commands, see ‘Running commands (agents): herdr TUI’ in workstation.md. Verify dated details against the current checkout.";
      };
    };
  };

  # Uncomment to install Agent Pets with the configured scale.
  /*
  config.xdg.configFile."opencode/plugins/agent-pets".source =
    if agentPetsScale == 1 then agentPets else
    pkgs.applyPatches {
      name = "agent-pets-opencode-${agentPetsVersion}-${toString agentPetsScale}x";
      src = agentPets;
      patches = [ (pkgs.replaceVars ./opencode/agent-pets-scale.patch { scale = toString agentPetsScale; }) ];
    };
  */
}
