-- Window and workspace motion. Read again by porsche-theme on every switch, as
-- each theme moves in its own way. Quickshell animates its own panels.
local gpu = require("porsche.profile").gpu

-- Follow the desktop-wide "reduce animations" setting (GTK and GNOME use the same one).
local setting = io.popen("gsettings get org.gnome.desktop.interface enable-animations 2>/dev/null")
local reduced = setting ~= nil and setting:read("*a"):match("false") ~= nil
if setting then setting:close() end
hl.config({ animations = { enabled = not reduced } })

local id = io.open((os.getenv("XDG_DATA_HOME") or os.getenv("HOME") .. "/.local/share") .. "/porsche-rice/theme/id")
local theme = id and id:read("*l") or "porsche"
if id then id:close() end

hl.curve("launch", { type = "bezier", points = { { 0.12, 0.9 }, { 0.2, 1 } } })    -- off the line, long coast
hl.curve("drift",  { type = "bezier", points = { { 0.22, 0.8 }, { 0.24, 1 } } })   -- softer, for holograms
hl.curve("swift",  { type = "bezier", points = { { 0.4, 0 }, { 0.2, 1 } } })

local motion = theme == "night-harbor"
    -- Windows materialise almost in place; workspaces dissolve into each other.
    and { curve = "drift", open = "popin 95%", close = "popin 97%", fadeIn = 4.5, workspace = "slidefade 8%" }
    -- Windows shoot forward; workspaces pass by.
    or { curve = "launch", open = "popin 88%", close = "popin 93%", fadeIn = 2.5, workspace = "slidefade 24%" }

-- Speeds are in tenths of a second; shorter when the CPU is drawing.
local s = gpu and 1 or 0.6
local function animate(leaf, speed, curve, style)
    hl.animation({ leaf = leaf, enabled = true, speed = speed * s, bezier = curve, style = style })
end
animate("global",           5,   motion.curve)
animate("windowsIn",        4.5, motion.curve, motion.open)
animate("windowsOut",       2.5, "swift", motion.close)
animate("windowsMove",      4,   motion.curve)
animate("fade",             3,   "swift")
animate("fadeIn",           motion.fadeIn, "swift")
animate("fadeOut",          2.2, "swift")
animate("fadeSwitch",       3.5, "swift")   -- opacity on focus
animate("fadeGlow",         4,   "swift")   -- neon on focus
animate("border",           4.5, motion.curve)
animate("workspaces",       4.5, motion.curve, motion.workspace)
animate("specialWorkspace", 4,   motion.curve, "slidefadevert 15%")
hl.animation({ leaf = "layers", enabled = false })
