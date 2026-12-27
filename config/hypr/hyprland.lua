-- Porsche Retrowave: entry point. Each concern lives in its own file.
require("porsche.monitors")
require("porsche.environment")
require("porsche.look")
require("porsche.animations")
require("porsche.input")
require("porsche.rules")
require("porsche.binds")
require("porsche.autostart")

-- Your own overrides go in ~/.config/hypr/local.lua. The installer creates it
-- once and never touches it again.
local override = io.open(os.getenv("HOME") .. "/.config/hypr/local.lua")
if override then
    override:close()
    require("local")
end
