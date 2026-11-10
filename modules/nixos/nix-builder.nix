# Lets this host act as a remote Nix builder: clients log in over SSH as
# dylandy (see distributed-builds.nix), and ssh-ng builds require a trusted
# user so the client can hand over derivations and unsigned inputs.
{
  # Merged with the default [ "root" ].
  nix.settings.trusted-users = [ "dylandy" ];
}
