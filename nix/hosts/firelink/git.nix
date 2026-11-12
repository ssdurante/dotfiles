{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.gh ];

  # Written to /etc/gitconfig; `git config --global` still works on top of it.
  programs.git = {
    enable = true;
    config = {
      user = {
        name = "Samuel Durante";
        email = "samueldurante.h@gmail.com";
        signingkey = "/home/samuel/.ssh/id_ed25519.pub";
      };
      init.defaultBranch = "main";
      gpg.format = "ssh";
      commit.gpgsign = true;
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

  # Pin GitHub's host key so the first clone doesn't prompt.
  programs.ssh.knownHosts."github.com".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
}
