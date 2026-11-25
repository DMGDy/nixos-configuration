# Offload Nix builds over Tailscale to the machines below (each imports
# nix-builder.nix). framework_desktop is the primary builder; ryzen_rtx is the
# backup. A host never lists itself, so ryzen_rtx offloads only to
# framework_desktop; framework_desktop doesn't import this module.
#
# The nix-daemon makes these SSH connections as root, so root's SSH setup is
# what matters, not dylandy's. Port 22 on a Tailscale IP is Tailscale SSH
# (tailscale.nix sets --ssh): access is decided by the tailnet ACL, not SSH
# keys. With the default "check" action the connection waits for browser
# re-auth every check period and offloaded builds hang, so the ACL needs
# "accept" for every client -> builder pair.
{ config, lib, ... }:

let
  builders = [
    {
      host = "framework-amd-ai395"; # framework_desktop
      # Tailscale IPs; MagicDNS names don't resolve (--accept-dns=false).
      hostName = "100.121.118.113";
      maxJobs = 4;
      speedFactor = 2;
      # Tailscale SSH's ed25519 host key, base64-encoded, so root never hits
      # an unknown-host prompt.
      publicHostKey = "c3NoLWVkMjU1MTkgQUFBQUMzTnphQzFsWkRJMU5URTVBQUFBSUhrUXNIZUgxOGxxZVpRa09rSGhKNnRtTWYxLzFCaHY5VSt2N2srYzBidFU=";
    }
    {
      host = "nixos-gaming"; # ryzen_rtx, the backup
      hostName = "100.114.132.36";
      maxJobs = 2;
      speedFactor = 1;
      publicHostKey = "c3NoLWVkMjU1MTkgQUFBQUMzTnphQzFsWkRJMU5URTVBQUFBSUNiNTdoaTI5Uk9sNjMxMjQ5TE1md1dZSzVVdFgyQzZvUWx0c3NOMk5HNy8=";
    }
  ];
in
{
  nix.distributedBuilds = true;
  # Builders fetch from cache.nixos.org themselves instead of receiving
  # every input over the link from here.
  nix.settings.builders-use-substitutes = true;

  nix.buildMachines = map (b: removeAttrs b [ "host" ] // {
    sshUser = "dylandy";
    protocol = "ssh-ng";
    system = "x86_64-linux";
    supportedFeatures = [ "big-parallel" "kvm" "nixos-test" "benchmark" ];
  }) (lib.filter (b: b.host != config.networking.hostName) builders);
}
