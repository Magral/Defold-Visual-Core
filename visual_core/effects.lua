local M = {}
local PARAMS = hash("effect_params")

function M.apply(node, material, time, strength, detail, seed)
    gui.set_material(node, material)
    M.update(node, time, strength, detail, seed)
end

function M.update(node, time, strength, detail, seed)
    local settings = vmath.vector4(time, math.max(0, math.min(1, strength)), detail, seed % 997)
    gui.set(node, PARAMS, settings)
end

return M
