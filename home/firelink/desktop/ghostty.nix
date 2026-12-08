{ ... }:

{
  programs.ghostty = {
    enable = true;
    # Ghostty ships its own default font and ignores fontconfig's monospace
    # alias, so it needs the font set explicitly.
    settings.font-family = "Iosevka Nerd Font";
  };
}
