{ config, lib, pkgs, ... }:

let
  settings = "${config.home.homeDirectory}/.claude/settings.json";

  # Never credit Claude in commits or PRs: no Co-Authored-By trailer and no
  # "Generated with Claude Code" line.
  enforced = pkgs.writeText "claude-settings.json" (builtins.toJSON {
    attribution = {
      commit = "";
      pr = "";
    };
    # Older name of the same setting, for older Claude Code versions.
    includeCoAuthoredBy = false;
  });
in
{
  # Claude Code and cc-clip write to settings.json too (model, hooks, theme),
  # so these keys are merged into it on every activation instead of owning
  # the whole file.
  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "$(dirname ${settings})"
    if [ -s ${settings} ]; then
      tmp="$(mktemp)"
      run ${lib.getExe pkgs.jq} -s '.[0] * .[1]' ${settings} ${enforced} > "$tmp"
      run install -m644 "$tmp" ${settings}
      rm -f "$tmp"
    else
      run install -m644 ${enforced} ${settings}
    fi
  '';
}
