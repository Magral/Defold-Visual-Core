local M = {}

local profiles = {
    low = { detail = 1, particles = 16, segments = 16, vignette = false },
    medium = { detail = 2, particles = 32, segments = 32, vignette = true },
    high = { detail = 3, particles = 64, segments = 48, vignette = true },
}

function M.profile(name, overrides)
    local limits = assert(profiles[name], "unknown visual quality profile")
    overrides = overrides or {}
    local result = {}
    for key, value in pairs(limits) do
        result[key] = value
    end
    for _, effect in ipairs({ "noise", "water", "tissue", "atmosphere", "impact", "slash", "lightning", "light_rays", "biome_surface", "fire", "smoke", "fog", "dissolve", "magic_circle", "cracks", "membrane", "bioluminescence", "vignette", "geometry", "clouds", "vegetation", "caustics", "rain", "snow", "sandstorm", "spores", "flora", "crystal", "light_mask", "texture_atlas", "aquatic", "aurora", "vegetation_field", "surface_material" }) do
        if overrides[effect] ~= nil then
            result[effect] = overrides[effect] == true
        elseif result[effect] == nil then
            result[effect] = true
        end
    end
    if overrides.particles == false then
        result.particles = 0
    end
    return result
end

return M
