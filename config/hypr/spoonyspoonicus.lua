hl.on("hyprland.start", function()
  hl.exec_cmd("$HOME/.local/bin/spoony-wall")
  hl.exec_cmd("qs -c spoonyspoonicus")
end)

hl.bind("SUPER + T", hl.dsp.exec_cmd("qs -c spoonyspoonicus ipc call themes toggle"))

-- glass look
hl.config({
  general = { gaps_in = 5, gaps_out = 12, border_size = 2 },
  decoration = {
    rounding = 16,
    active_opacity = 0.96,
    inactive_opacity = 0.88,
    blur = { enabled = true, size = 8, passes = 3, noise = 0.02,
             vibrancy = 0.25, new_optimizations = true },
    shadow = { enabled = true, range = 24, render_power = 3 },
  },
})
hl.layer_rule({ match = { namespace = "spoonyspoonicus" }, blur = true, ignore_alpha = 0.3 })

-- animations
hl.curve("bounce", { type = "bezier", points = { {0.05, 0.9}, {0.1, 1.08} } })
hl.curve("smooth", { type = "bezier", points = { {0.22, 1}, {0.36, 1} } })
hl.animation({ leaf = "windows", enabled = true, speed = 5, bezier = "bounce", style = "popin 80%" })
hl.animation({ leaf = "layers", enabled = true, speed = 4, bezier = "smooth", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "smooth" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "smooth", style = "slidefade 20%" })

-- shell shortcuts
hl.on("hyprland.start", function()
  hl.exec_cmd("wl-paste --watch cliphist store")
end)
local function ipc(f) return hl.dsp.exec_cmd("qs -c spoonyspoonicus ipc call shell " .. f) end
hl.bind("SUPER + D", ipc("apps"))
hl.bind("SUPER + V", ipc("clip"))
hl.bind("SUPER + N", ipc("notifs"))
hl.bind("SUPER + L", ipc("lock"))
hl.bind("SUPER + SHIFT + S", hl.dsp.exec_cmd([[sh -c 'g=$(slurp) && grim -g "$g" - | satty --filename -']]))
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))

-- maximalist extras
hl.bind("SUPER + M", ipc("maxi"))
hl.config({ general = { border_size = 4, gaps_in = 8, gaps_out = 18 } })
hl.curve("linear", { type = "bezier", points = { {0, 0}, {1, 1} } })
-- spinning border; set enabled = false to save battery
hl.animation({ leaf = "borderangle", enabled = true, speed = 60, bezier = "linear", style = "loop" })
