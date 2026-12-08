-- Hyprland config for firelink, written to ~/.config/hypr by ../hyprland.nix.

-- Dell P2425H: its preferred mode is 60 Hz, but it does 100 Hz.
hl.monitor({ output = "DP-2", mode = "1920x1080@100", position = "auto", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

local terminal    = "ghostty"
local fileManager = "nautilus"
local menu        = "fuzzel"

-- waybar, hypridle and the polkit agent are systemd user units started with
-- graphical-session.target (../hyprland.nix); mako starts on D-Bus.
hl.on("hyprland.start", function()
    hl.exec_cmd("tailscale systray")
end)

hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
-- Without an input method (ibus/fcitx), GTK 4 apps like Ghostty drop dead
-- keys on Wayland; GTK's own one composes them (and reads ~/.XCompose).
hl.env("GTK_IM_MODULE", "simple")

-- Gruvbox, to match Ghostty.
hl.config({
    general = {
        gaps_in     = 4,
        gaps_out    = 8,
        border_size = 2,
        col = {
            active_border   = "rgb(d79921)",
            inactive_border = "rgb(504945)",
        },
        layout = "dwindle",
    },

    decoration = {
        rounding = 6,
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        background_color        = "rgb(282828)",
    },

    input = {
        -- Dead keys like the Mac's Brazilian - Pro: ' + c = ç (see XCompose).
        kb_layout    = "us",
        kb_variant   = "intl",
        follow_mouse  = 1,
        -- Flat: pointer speed doesn't grow with hand speed, and sensitivity
        -- is a plain multiplier (1 + sensitivity, so -0.6 is 0.4x).
        accel_profile = "flat",
        sensitivity   = -0.6,
    },

    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },
})

---------------------
---- KEYBINDINGS ----
---------------------

-- Hyprland's default binds (example/hyprland.lua), with screenshots on Super+S
-- instead of the scratchpad.
local mainMod = "SUPER"

hl.bind(mainMod .. " + Q", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(mainMod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
end

for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Screenshots open in satty to annotate. Enter (or its copy button) copies
-- and saves to ~/Pictures/Screenshots; Esc discards. --freeze stops the screen
-- while selecting an area (uses hyprpicker).
local shot = "grimblast --freeze save %s - | satty --filename -"
    .. " --output-filename '~/Pictures/Screenshots/%%Y-%%m-%%d_%%H-%%M-%%S.png'"
    .. " --copy-command wl-copy --early-exit"
    .. " --actions-on-enter save-to-clipboard,save-to-file,exit"
    .. " --actions-on-right-click save-to-clipboard,save-to-file,exit"
hl.bind("Print",                   hl.dsp.exec_cmd(string.format(shot, "area")))
hl.bind("SHIFT + Print",           hl.dsp.exec_cmd(string.format(shot, "output")))
-- In place of the default scratchpad binds: Super+S copies an area straight
-- to the clipboard, Super+Shift+S opens it in the editor.
hl.bind(mainMod .. " + S",         hl.dsp.exec_cmd("grimblast --notify --freeze copy area"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(string.format(shot, "area")))

hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
