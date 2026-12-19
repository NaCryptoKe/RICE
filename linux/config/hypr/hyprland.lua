-- Hyprland 0.55+ Lua config. See https://wiki.hypr.land/Configuring/Start/

local terminal = "kitty"

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
    general = {
        gaps_in = 8,
        gaps_out = 8,

        border_size = 1,

        col = {
            active_border = "rgba(007AFFFF)",
            inactive_border = "rgba(545458A6)",
        },
        allow_tearing = false,
    },
})

---------------
---- INPUT ----
---------------
hl.config({
    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_model = "",
        kb_options = "",

        touchpad = {
            scroll_factor = 0.6,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
