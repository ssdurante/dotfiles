{ ... }:

{
  # Mainly for Claude in Chrome, which has no Firefox version. Its
  # extensions come from policy in hosts/firelink/desktop.nix: on Linux,
  # Chrome doesn't load extensions from the home directory.
  programs.google-chrome.enable = true;
}
