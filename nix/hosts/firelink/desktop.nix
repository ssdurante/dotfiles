{ pkgs, ... }:

let
  # Windows-style bottom taskbar (Dash to Panel defaults to the bottom edge)
  # plus tray icons for apps that use them.
  extensions = with pkgs.gnomeExtensions; [
    dash-to-panel
    appindicator
  ];

  monoFont = "Iosevka Nerd Font";

  # Ghostty and Zed ship their own default fonts and ignore fontconfig's
  # monospace alias, so they need the font set explicitly.
  ghosttyConfig = pkgs.writeText "config.ghostty" ''
    font-family = "${monoFont}"

    # keyd turns Cmd into Ctrl (keyboard.nix). Cmd+C copies only when there's
    # a selection; otherwise Ctrl+C reaches the shell as an interrupt.
    keybind = performable:ctrl+c=copy_to_clipboard
    keybind = ctrl+v=paste_from_clipboard
    # Option+Backspace arrives as Ctrl+Backspace; send ^W (delete word).
    keybind = ctrl+backspace=text:\x17
    # Cmd+Backspace arrives as Ctrl+Shift+Backspace; send ^U (delete line).
    keybind = ctrl+shift+backspace=text:\x15
  '';
in
{
  # GNOME on Wayland for using firelink directly at the machine.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # firelink is still a server: GDM suspends the machine after ~20 min idle at
  # the login screen by default, which would drop SSH and anything running.
  services.displayManager.gdm.autoSuspend = false;
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  # The GNOME module turns NetworkManager on by default; keep the existing
  # dhcpcd setup so the SSH address doesn't change under us.
  networking.networkmanager.enable = false;

  # amdgpu (RX 7600) is in the mainline kernel; this pulls in Mesa + Vulkan.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  security.rtkit.enable = true;

  services.xserver.xkb.layout = "us";

  environment.gnome.excludePackages = with pkgs; [
    epiphany
    geary
    gnome-tour
    gnome-music
    totem
  ];

  # System-wide defaults (not locks): changing them in GNOME still works.
  programs.dconf.profiles.user.databases = [{
    settings = {
      "org/gnome/shell" = {
        enabled-extensions = map (e: e.extensionUuid) extensions;
      };
      "org/gnome/desktop/wm/preferences" = {
        button-layout = "appmenu:minimize,maximize,close";
      };
      "org/gnome/desktop/interface" = {
        monospace-font-name = "${monoFont} 11";
      };
    };
  }];

  environment.systemPackages = with pkgs; [
    ghostty
    firefox
    gnome-tweaks
    zed-editor
    # nixpkgs names the CLI `zeditor`; expose the usual `zed` too.
    (runCommand "zed-cli" { } ''
      mkdir -p $out/bin
      ln -s ${zed-editor}/bin/zeditor $out/bin/zed
    '')
  ] ++ extensions;

  fonts.packages = [ pkgs.nerd-fonts.iosevka ];
  fonts.fontconfig.defaultFonts.monospace = [ monoFont ];

  systemd.tmpfiles.rules = [
    "L+ /home/samuel/.config/ghostty/config.ghostty - - - - ${ghosttyConfig}"
    # Zed rewrites settings.json from its UI, so only seed it when missing
    # instead of symlinking a read-only file from the store.
    "d /home/samuel/.config/zed 0755 samuel users -"
    ''f /home/samuel/.config/zed/settings.json 0644 samuel users - {"buffer_font_family": "${monoFont}", "terminal": {"font_family": "${monoFont}"}}''
    # macOS keybindings for Zed on top of keyd; see zed/keymap-from-macos.py.
    "L+ /home/samuel/.config/zed/keymap.json - - - - ${./zed/keymap.json}"
  ];
}
