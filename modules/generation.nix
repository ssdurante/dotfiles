{ inputs, ... }:

let
  inherit (inputs) self;
in
{
  # Each generation is named after the commit it was built from ("<rev>-dirty"
  # with uncommitted changes), in `nixos-version --configuration-revision`,
  # `nixos-rebuild list-generations` and the boot menu.
  system.configurationRevision = self.rev or self.dirtyRev or "unknown";
  system.nixos.label = self.shortRev or self.dirtyShortRev or "unknown";

  # The exact source of the running system, at /etc/dotfiles.
  environment.etc.dotfiles.source = self.outPath;
}
