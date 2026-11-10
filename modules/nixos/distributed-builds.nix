# Offload Nix builds to framework_desktop (framework-amd-ai395, imports
# nix-builder.nix) over Tailscale.
#
# The nix-daemon makes this SSH connection as root, so root's SSH setup is
# what matters, not dylandy's. Port 22 on the Tailscale IP is Tailscale SSH
# (tailscale.nix sets --ssh): access is decided by the tailnet ACL, not SSH
# keys. With the default "check" action the connection waits for browser
# re-auth every check period and offloaded builds hang, so the ACL needs
# "accept" for this host pair.
{
  nix.distributedBuilds = true;
  # The builder fetches from cache.nixos.org itself instead of receiving
  # every input over the link from here.
  nix.settings.builders-use-substitutes = true;

  nix.buildMachines = [
    {
      # Tailscale IP; MagicDNS names don't resolve here (--accept-dns=false).
      hostName = "100.121.118.113";
      sshUser = "dylandy";
      protocol = "ssh-ng";
      system = "x86_64-linux";
      maxJobs = 4;
      speedFactor = 2;
      supportedFeatures = [ "big-parallel" "kvm" "nixos-test" "benchmark" ];
      # Tailscale SSH's ed25519 host key, base64-encoded, so root never hits
      # an unknown-host prompt.
      publicHostKey = "c3NoLWVkMjU1MTkgQUFBQUMzTnphQzFsWkRJMU5URTVBQUFBSUhrUXNIZUgxOGxxZVpRa09rSGhKNnRtTWYxLzFCaHY5VSt2N2srYzBidFU=";
    }
  ];
}
