local gpu = require("porsche.profile").gpu

hl.config({ animations = { enabled = true } })

hl.curve("glide", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("swift", { type = "bezier", points = { { 0.4, 0 }, { 0.2, 1 } } })

-- Speeds are in tenths of a second; shorter when the CPU is drawing.
local s = gpu and 1 or 0.6
hl.animation({ leaf = "global",     enabled = true, speed = 5 * s,   bezier = "glide" })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 4.5 * s, bezier = "glide", style = "popin 88%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 2.5 * s, bezier = "swift", style = "popin 92%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4.5 * s, bezier = "glide" })
hl.animation({ leaf = "fade",       enabled = true, speed = 3 * s,   bezier = "swift" })
hl.animation({ leaf = "border",     enabled = true, speed = 6 * s,   bezier = "glide" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5 * s,   bezier = "glide", style = "slidefade 20%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4 * s, bezier = "glide", style = "slidefadevert 20%" })
-- Quickshell animates its own panels.
hl.animation({ leaf = "layers", enabled = false })
