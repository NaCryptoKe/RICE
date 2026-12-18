hl.config({
    general = {
        border_size = 3
    },
})

monitor=,preferred,auto,1

$mod = SUPER

bind = $mod, T, exec, kitty
bind = $mod, D, exec, fuzzel
bind = $mod, Q, killactive
bind = $mod SHIFT, E, exit

exec-once = waybar
