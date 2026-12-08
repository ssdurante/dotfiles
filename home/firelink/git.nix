{ config, pkgs, ... }:

{
  home.packages = [ pkgs.gh ];

  programs.git = {
    enable = true;

    # Name and email come from 1Password (secrets.nix), not from the repo.
    includes = [ { path = config.programs.onepassword-secrets.templatePaths.gitIdentity; } ];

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
      };
    };
  };
}
