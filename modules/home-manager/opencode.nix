{ config, ... }:

let
  knowledgeBase = "${config.home.homeDirectory}/knowledge-base";
in
{
  programs.opencode = {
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
}
