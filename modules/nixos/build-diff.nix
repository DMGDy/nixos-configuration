# build-diff (~/Other/build-diff): the build comparison web service, its cache
# builder and the sandboxed "ask" chat, as systemd services. Only imported by
# framework_desktop (build-diff.resideo.com). The module itself lives in the
# build-diff repository (flake input `build-diff`, nixosModules.default); this
# file sets it up for this machine. See ~/knowledge-base/build-diff-and-static-deltas.md.
#
#   systemctl status build-diff build-diff-cache
#   tail -f /run/log/build-diff.log  # request log, delta and ask output
#   journalctl -fu build-diff        # start/stop/crash messages from systemd
#   journalctl -fu build-diff-cache
#
# Deploying a new version: push build-diff, then `nix flake update build-diff`
# here and rebuild; the services restart on the new package (open ask chats and
# running delta jobs are lost). The web page (index.html, app.js) is still copied
# into /var/www/html by hand.
{ inputs, pkgs, ... }:
let
  home = "/home/dylandy";
in
{
  imports = [ inputs.build-diff.nixosModules.default ];

  services.build-diff = {
    enable = true;
    # Everything runs as dylandy: AllProjects points into ~/{GOP,QUICK,...},
    # and the services use acli's Jira login, the Copilot home and the SSH keys.
    user = "dylandy";
    group = "users";
    publicUrl = "http://build-diff.resideo.com";
    dataDir = "/var/www/html"; # cache.db, ask.db, AllProjects, distros.txt, build-diff_logs
    deltaScript = "${home}/Other/generate_static_delta/generate_static_delta.py";
    deltaOutputDir = "${home}/Other/generate_static_delta";
    ostreeRepo = "/var/www/html/ostree_repo";
    # Server output (requests, deltas, asks) goes to this file, not the journal.
    # /run is RAM: the file is empty again after a reboot.
    logFile = "/run/log/build-diff.log";
    # ask's Jira lookups run acli on the server
    extraPath = [ pkgs.acli ];
    ask = {
      enable = true;
      model = "gpt-6.2-astra";
      effort = "medium";
      web.enable = true; # internal sources first; controlled public HTTPS fallback
      # SecurityApp is used for multiple programs; make the ambiguity explicit.
      source.repositories = {
        security-quick.aliases = [ "SecurityApp" ];
        security-app.aliases = [ "SecurityApp" ];
      };
      copilotBin = "${home}/.local/bin/copilot"; # self-updating, outside Nix
      copilotHome = "${home}/.local/share/build-diff/copilot-home";
      jiraTokenFile = "${home}/.secrets/jira";
    };
  };
}
