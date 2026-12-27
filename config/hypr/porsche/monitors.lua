-- Uses each monitor's preferred mode at 100% scale.
-- Pin a specific mode in local.lua, for example:
--   hl.monitor({ output = "DP-1", mode = "2560x1440@144", position = "auto", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
