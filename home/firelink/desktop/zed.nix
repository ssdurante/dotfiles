{ config, pkgs, ... }:

{
  programs.zed-editor = {
    enable = true;
    # Zed ignores fontconfig's monospace alias. These are merged into
    # settings.json, which stays writable for Zed's own UI.
    userSettings = {
      buffer_font_family = "Iosevka Nerd Font";
      terminal.font_family = "Iosevka Nerd Font";
    };
  };

  # nixpkgs names the CLI `zeditor`; expose the usual `zed` too.
  home.packages = [
    (pkgs.runCommand "zed-cli" { } ''
      mkdir -p $out/bin
      ln -s ${config.programs.zed-editor.package}/bin/zeditor $out/bin/zed
    '')
  ];
}
