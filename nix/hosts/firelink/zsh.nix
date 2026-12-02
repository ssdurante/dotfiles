{ lib, pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    ohMyZsh = {
      enable = true;
      theme = "dst";
      plugins = [ "git" ];
    };

    shellAliases = {
      ls = "ls --color";
      gbd = "git branch | grep -v main | xargs git branch -D";
      gfap = "git fetch --all --prune";
      nd = "nix develop --command zsh";
    };

    interactiveShellInit = lib.mkMerge [
      ''
        wtc() { git worktree add -b "$1" "../$1"; }
        export EDITOR=vim
      ''
      (lib.mkOrder 2000 ''
        source ${pkgs.zsh-history-search-multi-word}/share/zsh/zsh-history-search-multi-word/history-search-multi-word.plugin.zsh
      '')
    ];
  };

  users.users.samuel.shell = pkgs.zsh;

  # Hooks into zsh and ships nix-direnv, so `use flake` in .envrc is cached.
  programs.direnv.enable = true;

  systemd.tmpfiles.rules = [
    "f /home/samuel/.zshrc 0644 samuel users -"
  ];
}
