-- Runtime controls for sprite_surface_2d. Sampler textures are bound in the Sprite component.
local M = {}

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function range(value, default, low, high, name)
    if value == nil then value = default end
    assert(finite(value) and value >= low and value <= high,
        "invalid surface material parameter: " .. name)
    return value
end

local function color_component(color, index, key)
    local value = color[key]
    if value == nil then value = color[index] end
    return range(value, 1.0, 0.0, 1.0, "emission_color." .. key)
end

function M.apply(sprite_url, options)
    assert(sprite_url ~= nil, "sprite component URL is required")
    options = options or {}
    assert(type(options) == "table", "surface options must be a table")

    local emission = options.emission_color or { 1, 1, 1 }
    assert(type(emission) == "table", "emission_color must be a table")

    go.set(sprite_url, hash("surface_params"), vmath.vector4(
        range(options.specular_strength, 1.0, 0.0, 4.0, "specular_strength"),
        range(options.ao_strength, 1.0, 0.0, 1.0, "ao_strength"),
        range(options.emission_strength, 0.0, 0.0, 8.0, "emission_strength"),
        0.0
    ))
    go.set(sprite_url, hash("normal_params"), vmath.vector4(
        range(options.normal_strength, 1.0, 0.0, 1.0, "normal_strength"),
        0.0, 0.0, 0.0
    ))
    go.set(sprite_url, hash("emission_color"), vmath.vector4(
        color_component(emission, 1, "r"),
        color_component(emission, 2, "g"),
        color_component(emission, 3, "b"),
        1.0
    ))
end

M.update = M.apply

return M
