local planet = require "visual_core.planet_map"
local identity = require "visual_core.procedural_identity"
local portrait = require "visual_core.species_portrait"
local settlement = require "visual_core.settlement_art"
local textures = require "visual_core.procedural_texture"
local cache = require "visual_core.texture_cache"
local surface_cache = cache.new(4, 4 * 128 * 128 * 8)

local M = {}
local forest = { id = 1, biome = "forest", elevation = 0.65, temperature = 0.59 }
local ocean = { id = 2, biome = "ocean" }
local color = { r = 0.18, g = 0.54, b = 0.42 }

function M.render(mode, seed, strength)
    if mode == "surface_texture" or mode == "surface_normal" then
        local relief = math.floor(strength * 100 + 0.5) / 100
        local key = tostring(seed) .. ":" .. tostring(relief)
        local entry = surface_cache:get(key)
        if not entry then
            local color_pixels, normal_pixels = textures.generate(128, 128, seed, {
                style = ({ "stone", "soil", "organic", "ice" })[seed % 4 + 1],
                strength = relief * 5, cells = 5, octaves = 4,
            })
            entry = { color = color_pixels, normal = normal_pixels }
            surface_cache:put(key, entry, #color_pixels + #normal_pixels)
        end
        return mode == "surface_texture" and entry.color or entry.normal, 128, 128
    elseif mode == "planet" then
        return planet.rasterize({ forest, ocean, ocean, forest }, { color, color, color, color },
            seed, 192, 128, { r = 0.09, g = 0.22, b = 0.38 }, strength >= 0.5,
            { columns = 2, rows = 2 }), 192, 128
    elseif mode == "space" then
        return planet.space(seed), planet.SPACE_WIDTH, planet.SPACE_HEIGHT
    elseif mode == "landscape" or mode == "settlement" then
        local pixels = planet.landscape(forest, color, seed)
        if mode == "settlement" then
            local art = settlement.rasterize(seed, forest, math.floor(strength * 4),
                { x = 0.86, y = 0.59, z = 0.32 }, 5)
            pixels = settlement.in_landscape(pixels, planet.REGION_WIDTH, planet.REGION_HEIGHT, art, false)
        end
        return pixels, planet.REGION_WIDTH, planet.REGION_HEIGHT
    elseif mode == "portrait" then
        return portrait.rasterize({ id = 1, role = "predator", traits = { defense = strength } }, seed),
            portrait.SIZE, portrait.SIZE
    elseif mode == "palette" then
        local palette = identity.palette(seed, { temperature = strength, moisture = 0.65, ocean_share = 0.4 })
        local keys = {}
        for key in pairs(palette.biome_colors) do keys[#keys + 1] = key end
        table.sort(keys)
        local row = {}
        for _, key in ipairs(keys) do
            local c = palette.biome_colors[key]
            row[#row + 1] = string.rep(string.char(math.floor(c.r * 255), math.floor(c.g * 255),
                math.floor(c.b * 255), 255), 16)
        end
        return string.rep(table.concat(row), 32), #keys * 16, 32
    end
    error("unknown raster effect " .. tostring(mode))
end

return M
