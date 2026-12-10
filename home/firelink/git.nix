{ config, pkgs, ... }:

let
  op = config.programs.onepassword-secrets;
in
{
  home.packages = [ pkgs.gh ];

  programs.git = {
    enable = true;

    # Name and email come from 1Password (secrets.nix), not from the repo.
    # Personal email by default; any repo with a ranqialabs remote always gets
    # Ranqia's (later includes win). Elsewhere `git ranqia` switches the current
    # repo and `git personal` switches back. `git whoami` shows which is in use.
    includes = [
      { path = op.templatePaths.gitIdentity; }
      {
        path = op.templatePaths.gitIdentityRanqia;
        condition = "hasconfig:remote.*.url:git@github.com:ranqialabs/**";
      }
      {
        path = op.templatePaths.gitIdentityRanqia;
        condition = "hasconfig:remote.*.url:https://github.com/ranqialabs/**";
      }
    ];

    signing = {
      format = "ssh";
      key = "${config.home.homeDirectory}/.ssh/id_ed25519.pub";
      signByDefault = true;
    };

    settings = {
      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      alias = {
        coma = "checkout main";
        cob = "checkout -b";
        poma = "pull origin main";
        pu = "push origin HEAD";
        puf = "push origin HEAD --force";
        co = "checkout";
        lg = "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
        cm = "commit";
        ac = "!git add -A && git commit";
        st = "status";
        tags = "tag -l";
        bd = "branch -D";
        branches = "branch -a";
        remotes = "remote -v";
        cma = "commit --amend --no-edit";
        ranqia = "config --local include.path ${op.templatePaths.gitIdentityRanqia}";
        personal = "config --local --unset-all include.path identity-ranqia";
        whoami = "!echo \"$(git config user.name) <$(git config user.email)>\"";
      };
    };
  };
}
