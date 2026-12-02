{ lib, ... }:

# macOS-style shortcuts. Assumes the Keychron is on its Mac switch, so the
# bottom row is Ctrl / Option (alt) / Cmd (leftmeta) like a Mac keyboard.
#
# Cmd becomes a layer that sends Ctrl to apps (Cmd+C -> Ctrl+C), except for
# the system shortcuts mapped below, which keep Super for GNOME. Physical Ctrl
# is untouched, so Ctrl+C still interrupts in the terminal.
{
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      extraConfig = ''
        [main]
        leftmeta = layer(meta_mac)
        rightmeta = layer(meta_mac)

        # Unmapped keys are sent with Ctrl; mapped ones are sent as written.
        [meta_mac:C]
        # Cmd+Tab / Cmd+` switch apps / windows of the same app, holding Super
        # until Cmd is released so the GNOME switcher stays open.
        tab = swapm(app_switch_state, M-tab)
        ` = M-grave
        space = M-space
        h = M-h
        m = M-h
        left = home
        right = end
        up = C-home
        down = C-end
        [ = A-left
        ] = A-right
        # Delete to start / end of line. Not plain Ctrl+Backspace, which is
        # what Option+Backspace (delete word) sends below.
        backspace = C-S-backspace
        delete = C-S-delete

        [app_switch_state:M]
        tab = M-tab
        right = M-tab
        ` = M-S-tab
        left = M-S-tab

        [meta_mac+shift]
        left = S-home
        right = S-end
        up = C-S-home
        down = C-S-end
        3 = S-print
        4 = print
        5 = print
        # Previous / next tab, which is Ctrl+PageUp/PageDown in Linux apps.
        [ = C-pageup
        ] = C-pagedown
        # Keys mapped in meta_mac above; without these, Cmd+Shift+H would
        # fall through to Cmd+H (minimize) instead of reaching the app.
        h = C-S-h
        m = C-S-m
        space = C-S-space

        # Option+arrows / Option+Backspace work by word, like on macOS.
        [alt]
        left = C-left
        right = C-right
        backspace = C-backspace
      '';
    };
  };

  # GNOME side of the mapping above.
  programs.dconf.profiles.user.databases = [{
    settings = {
      # Cmd+Space opens the overview (search), like Spotlight. Super+Space
      # normally cycles keyboard layouts, which only has "us" here anyway.
      "org/gnome/desktop/wm/keybindings" = {
        switch-input-source = lib.gvariant.mkEmptyArray lib.gvariant.type.string;
        switch-input-source-backward = lib.gvariant.mkEmptyArray lib.gvariant.type.string;
      };
      "org/gnome/shell/keybindings" = {
        toggle-overview = [ "<Super>space" "<Super>s" ];
      };
    };
  }];
}
