{ pkgs, ... }:

let
  plugins = with pkgs.vimPlugins; [
    gruvbox
    vim-fugitive
    vim-commentary
    vim-surround

    # LSP + completion (pure vimscript, no node)
    vim-lsp
    asyncomplete-vim
    asyncomplete-lsp-vim
  ];

  vimPack = pkgs.linkFarm "vim-pack" (map (p: {
    name = "start/${p.pname}";
    path = p;
  }) plugins);
in
{
  programs.vim = {
    enable = true;
    defaultEditor = true;
  };

  # Global Rust toolchain so vim + rust-analyzer work outside a dev shell.
  # A project's `nix develop` shell comes first on PATH and overrides these.
  environment.systemPackages = with pkgs; [
    rustc
    cargo
    clippy
    rustfmt
    rust-analyzer
    gcc
  ];

  systemd.tmpfiles.rules = [
    "L+ /home/samuel/.vimrc - - - - ${../../../.vimrc-ssh}"
    "d /home/samuel/.vim 0755 samuel users -"
    "d /home/samuel/.vim/pack 0755 samuel users -"
    "L+ /home/samuel/.vim/pack/nix - - - - ${vimPack}"
  ];
}
