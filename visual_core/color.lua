-- Small normalized-RGBA color toolkit. All channels use the 0..1 range.
local M = {}

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function clamp(value)
    return math.max(0, math.min(1, value))
end

local function validate(color)
    assert(type(color) == "table", "color must be a table")
    for _, key in ipairs({ "r", "g", "b" }) do
        assert(finite(color[key]) and color[key] >= 0 and color[key] <= 1,
            "color channel " .. key .. " must be in 0..1")
    end
    local alpha = color.a == nil and 1 or color.a
    assert(finite(alpha) and alpha >= 0 and alpha <= 1, "color alpha must be in 0..1")
    return color.r, color.g, color.b, alpha
end

function M.new(r, g, b, a)
    assert(finite(r) and finite(g) and finite(b), "RGB channels must be finite")
    if a == nil then a = 1 end
    assert(finite(a), "alpha must be finite")
    return { r = clamp(r), g = clamp(g), b = clamp(b), a = clamp(a) }
end

function M.mix(first, second, amount)
    local ar, ag, ab, aa = validate(first)
    local br, bg, bb, ba = validate(second)
    assert(finite(amount), "mix amount must be finite")
    local t = clamp(amount)
    return M.new(ar + (br - ar) * t, ag + (bg - ag) * t,
        ab + (bb - ab) * t, aa + (ba - aa) * t)
end

function M.multiply(color, factor)
    local r, g, b, a = validate(color)
    assert(finite(factor) and factor >= 0, "color multiplier must be non-negative")
    return M.new(r * factor, g * factor, b * factor, a)
end

function M.with_alpha(color, alpha)
    local r, g, b = validate(color)
    assert(finite(alpha), "alpha must be finite")
    return M.new(r, g, b, alpha)
end

function M.premultiply(color)
    local r, g, b, a = validate(color)
    return M.new(r * a, g * a, b * a, a)
end

function M.unpremultiply(color)
    local r, g, b, a = validate(color)
    if a <= 0 then return M.new(0, 0, 0, 0) end
    return M.new(r / a, g / a, b / a, a)
end

function M.from_hex(value, alpha)
    assert(type(value) == "string", "hex color must be a string")
    local hex = value:gsub("^#", "")
    assert(#hex == 6 or #hex == 8, "hex color must contain 6 or 8 digits")
    assert(hex:match("^%x+$"), "invalid hex color")
    local r = tonumber(hex:sub(1, 2), 16) / 255
    local g = tonumber(hex:sub(3, 4), 16) / 255
    local b = tonumber(hex:sub(5, 6), 16) / 255
    if alpha == nil then
        alpha = #hex == 8 and tonumber(hex:sub(7, 8), 16) / 255 or 1
    end
    return M.new(r, g, b, alpha)
end

local function byte(value)
    return math.floor(clamp(value) * 255 + 0.5)
end

function M.to_bytes(color)
    local r, g, b, a = validate(color)
    return byte(r), byte(g), byte(b), byte(a)
end

function M.from_bytes(r, g, b, a)
    assert(finite(r) and finite(g) and finite(b), "byte RGB channels must be finite")
    if a == nil then a = 255 end
    assert(finite(a), "byte alpha must be finite")
    return M.new(r / 255, g / 255, b / 255, a / 255)
end

function M.to_hex(color, include_alpha)
    local r, g, b, a = M.to_bytes(color)
    if include_alpha then
        return string.format("#%02X%02X%02X%02X", r, g, b, a)
    end
    return string.format("#%02X%02X%02X", r, g, b)
end

function M.luminance(color)
    local r, g, b = validate(color)
    return r * 0.2126 + g * 0.7152 + b * 0.0722
end

function M.gradient(stops, amount)
    assert(type(stops) == "table" and #stops >= 2, "gradient expects at least two stops")
    assert(finite(amount), "gradient amount must be finite")
    local t = clamp(amount)
    local previous = stops[1]
    assert(type(previous) == "table" and finite(previous.at) and previous.at >= 0 and previous.at <= 1,
        "invalid first gradient stop")
    if t <= previous.at then return M.mix(previous.color, previous.color, 0) end
    for index = 2, #stops do
        local current = stops[index]
        assert(type(current) == "table" and finite(current.at) and current.at > previous.at
            and current.at <= 1, "gradient stops must increase within 0..1")
        if t <= current.at then
            return M.mix(previous.color, current.color,
                (t - previous.at) / (current.at - previous.at))
        end
        previous = current
    end
    return M.mix(previous.color, previous.color, 0)
end

return M
