local decals = require "visual_core.procedural_decal"

local kinds = { "crack", "rune", "scorch", "moss", "puddle", "footprints" }
local palettes = { "stone", "arcane", "soil", "forest", "ice", "organic" }

for index, kind in ipairs(kinds) do
    local rgba, width, height = decals.rasterize(kind, 42, 48, 40, {
        palette = palettes[index], detail = 3,
    })
    assert(width == 48 and height == 40 and #rgba == width * height * 4, kind)
    local repeated = decals.rasterize(kind, 42, width, height, {
        palette = palettes[index], detail = 3,
    })
    assert(rgba == repeated, kind .. " must be deterministic")
    local changed = decals.rasterize(kind, 43, width, height, {
        palette = palettes[index], detail = 3,
    })
    assert(rgba ~= changed, kind .. " should vary with seed")
    local visible, transparent = 0, 0
    for offset = 1, #rgba, 4 do
        local red, green, blue, alpha = rgba:byte(offset, offset + 3)
        if alpha > 0 then visible = visible + 1 else transparent = transparent + 1 end
        assert(red <= alpha and green <= alpha and blue <= alpha,
            kind .. " must use premultiplied alpha")
    end
    assert(visible > 0 and transparent > 0, kind .. " must contain a decal and transparent padding")
end

local faded = decals.rasterize("rune", 9, 32, 32, { opacity = 0 })
for offset = 4, #faded, 4 do
    assert(faded:byte(offset) == 0, "zero opacity must be transparent")
end
local alternate = decals.rasterize("rune", 9, 32, 32, { palette = "ice" })
local default = decals.rasterize("rune", 9, 32, 32)
assert(alternate ~= default, "palette selection must change decal colors")

assert(not pcall(decals.rasterize, "unknown", 1, 32, 32))
assert(not pcall(decals.rasterize, "rune", 1, 15, 32))
assert(not pcall(decals.rasterize, "rune", 1, 32, 32, { palette = "unknown" }))
assert(not pcall(decals.rasterize, "rune", 1, 32, 32, { opacity = 1.1 }))
assert(not pcall(decals.rasterize, "rune", 1, 32, 32, { detail = 5 }))

print("Procedural decal functional tests passed")
