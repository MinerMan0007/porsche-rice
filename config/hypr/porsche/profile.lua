-- True when there is a real GPU. Without one (e.g. in a virtual machine) the
-- CPU draws every frame, so blur and shadows are switched off.
-- Override from local.lua if the guess is wrong; see README.
for i = 128, 135 do
    local node = io.open("/dev/dri/renderD" .. i)
    if node then
        node:close()
        return { gpu = true }
    end
end
return { gpu = false }
