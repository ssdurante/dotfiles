{ config, lib, pkgs, ... }:

{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    oh-my-zsh = {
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

    initContent = lib.mkMerge [
      ''
        wtc() { git worktree add -b "$1" "../$1"; }

        # API keys from 1Password (secrets.nix).
        [[ -r ${config.xdg.configHome}/opnix/env.sh ]] && source ${config.xdg.configHome}/opnix/env.sh

        # cc-clip looks for this block and appends it again when it's missing.
        # >>> cc-clip PATH (do not edit) >>>
        export PATH="$HOME/.local/bin:$PATH"
        # <<< cc-clip PATH (do not edit) <<<
      ''
      (lib.mkOrder 2000 ''
        source ${pkgs.zsh-history-search-multi-word}/share/zsh/zsh-history-search-multi-word/history-search-multi-word.plugin.zsh
      '')
    ];
  };

  # `use flake` in .envrc, cached by nix-direnv.
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
