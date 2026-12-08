{ config, lib, ... }:

# Secrets come from the "Nix" vault in 1Password through opnix, read with a
# read-only service account whose token is in ~/.config/opnix/token (outside
# the repo and the store). They're fetched on every activation (switch and
# boot) and written to files in ~, so their values never enter /nix/store.
let
  op = config.programs.onepassword-secrets;

  # API keys exported in every shell: NAME = "op://Nix/<item>/<field>".
  envSecrets = {
  };

  # opnix wants camelCase secret names; ANTHROPIC_API_KEY -> envANTHROPICAPIKEY.
  envKey = name: "env" + lib.replaceStrings [ "_" ] [ "" ] name;
in
{
  programs.onepassword-secrets = {
    enable = true;
    tokenFile = "${config.home.homeDirectory}/.config/opnix/token";

    secrets = {
      gitName = {
        reference = "op://Nix/git/name";
        path = ".config/opnix/git/name";
      };
      gitEmail = {
        reference = "op://Nix/git/email";
        path = ".config/opnix/git/email";
      };
      gitPersonalEmail = {
        reference = "op://Nix/git/personal-email";
        path = ".config/opnix/git/personal-email";
      };
    } // lib.mapAttrs' (name: reference: lib.nameValuePair (envKey name) {
      inherit reference;
      path = ".config/opnix/env/${name}";
    }) envSecrets;

    templates = {
      # Included by git.nix.
      gitIdentity = {
        path = ".config/git/identity";
        content = ''
          [user]
          	name = ${op.placeholder.gitName}
          	email = ${op.placeholder.gitEmail}
        '';
      };
      # Included per repo by `git personal` (git.nix).
      gitIdentityPersonal = {
        path = ".config/git/identity-personal";
        content = ''
          [user]
          	email = ${op.placeholder.gitPersonalEmail}
        '';
      };
    } // lib.optionalAttrs (envSecrets != { }) {
      # Sourced by shell.nix.
      env = {
        path = ".config/opnix/env.sh";
        content = lib.concatStrings (lib.mapAttrsToList (name: _: ''
          export ${name}='${op.placeholder.${envKey name}}'
        '') envSecrets);
      };
    };
  };
}
