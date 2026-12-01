-- Soft contact and height-projected shadow masks in premultiplied RGBA.
local M = {}
local MAX_DIMENSION = 512

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function integer(value, low, high)
    return finite(value) and value % 1 == 0 and value >= low and value <= high
end

local function range(value, name, low, high)
    assert(finite(value) and value >= low and value <= high,
        "invalid shadow " .. name)
    return value
end

local function clamp(value, low, high)
    return math.max(low, math.min(high, value))
end

local function smooth(edge0, edge1, value)
    local t = clamp((value - edge0) / (edge1 - edge0), 0, 1)
    return t * t * (3 - 2 * t)
end

local function byte(value)
    return math.floor(clamp(value, 0, 255) + 0.5)
end

-- Returns a premultiplied RGBA mask. height=0 produces a contact shadow;
-- positive height offsets, spreads and softens the projected shadow.
function M.generate(width, height_pixels, options)
    assert(integer(width, 2, MAX_DIMENSION) and
        integer(height_pixels, 2, MAX_DIMENSION), "invalid shadow dimensions")
    options = options or {}
    assert(type(options) == "table", "shadow options must be a table")

    local center_x = range(options.center_x == nil and 0.5 or options.center_x,
        "center_x", 0, 1)
    local center_y = range(options.center_y == nil and 0.5 or options.center_y,
        "center_y", 0, 1)
    local radius_x = range(options.radius_x == nil and 0.36 or options.radius_x,
        "radius_x", 0.001, 1)
    local radius_y = range(options.radius_y == nil and 0.16 or options.radius_y,
        "radius_y", 0.001, 1)
    local softness = range(options.softness == nil and 0.32 or options.softness,
        "softness", 0.01, 1)
    local opacity = range(options.opacity == nil and 0.48 or options.opacity,
        "opacity", 0, 1)
    local elevation = range(options.height == nil and 0 or options.height,
        "height", 0, 1)
    local light_angle = options.light_angle == nil and -math.pi * 0.25 or options.light_angle
    local offset_scale = range(options.offset_scale == nil and 0.22 or options.offset_scale,
        "offset_scale", 0, 1)
    local spread = range(options.spread == nil and 0.55 or options.spread,
        "spread", 0, 2)
    local height_fade = range(options.height_fade == nil and 0.55 or options.height_fade,
        "height_fade", 0, 1)
    assert(finite(light_angle), "invalid shadow light_angle")

    local color = options.color or { r = 0.035, g = 0.045, b = 0.065 }
    assert(type(color) == "table", "shadow color must be a table")
    local red = range(color.r, "color.r", 0, 1)
    local green = range(color.g, "color.g", 0, 1)
    local blue = range(color.b, "color.b", 0, 1)

    local radius_scale = 1 + elevation * spread
    radius_x, radius_y = radius_x * radius_scale, radius_y * radius_scale
    center_x = center_x - math.cos(light_angle) * elevation * offset_scale
    center_y = center_y - math.sin(light_angle) * elevation * offset_scale
    opacity = opacity * (1 - elevation * height_fade)
    softness = math.min(1, softness + elevation * 0.18)

    local output = {}
    for y = 0, height_pixels - 1 do
        for x = 0, width - 1 do
            local dx = ((x + 0.5) / width - center_x) / radius_x
            local dy = ((y + 0.5) / height_pixels - center_y) / radius_y
            local distance = math.sqrt(dx * dx + dy * dy)
            local edge = 1 - smooth(1 - softness, 1, distance)
            local density = 1 - 0.18 * clamp(distance, 0, 1)
            local alpha = opacity * edge * density
            output[#output + 1] = string.char(
                byte(red * alpha * 255),
                byte(green * alpha * 255),
                byte(blue * alpha * 255),
                byte(alpha * 255))
        end
    end
    return table.concat(output)
end

return M
