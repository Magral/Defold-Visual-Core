-- Create a padded outline and a separate soft glow from an RGBA alpha mask.
local M = {}
local SQRT2 = 1.41421356237
local INF = 1000000000

local function finite(n)
    return type(n) == "number" and n == n and math.abs(n) < math.huge
end

local function integer(n, low, high)
    return finite(n) and n % 1 == 0 and n >= low and n <= high
end

local function clamp(n, low, high)
    return math.max(low, math.min(high, n))
end

local function color(options, key, fallback)
    local c = options[key] or fallback
    assert(type(c) == "table", "invalid " .. key)
    local r, g, b = c.r, c.g, c.b
    assert(finite(r) and finite(g) and finite(b)
        and r >= 0 and r <= 1 and g >= 0 and g <= 1 and b >= 0 and b <= 1,
        "invalid " .. key .. " components")
    return r, g, b
end

local function relax(dist, index, neighbor, cost)
    local candidate = dist[neighbor] + cost
    if candidate < dist[index] then dist[index] = candidate end
end

local function encode_layer(dist, inside, width, height, rgb, alpha_for)
    local r, g, b = rgb[1], rgb[2], rgb[3]
    local output = {}
    for i = 1, width * height do
        local alpha = inside[i] and 0 or alpha_for(dist[i])
        alpha = clamp(alpha, 0, 1)
        output[i] = string.char(
            math.floor(r * alpha * 255 + 0.5),
            math.floor(g * alpha * 255 + 0.5),
            math.floor(b * alpha * 255 + 0.5),
            math.floor(alpha * 255 + 0.5))
    end
    return table.concat(output)
end

function M.generate(width, height, rgba, options)
    assert(integer(width, 1, 512) and integer(height, 1, 512), "invalid image dimensions")
    assert(type(rgba) == "string" and #rgba == width * height * 4, "expected RGBA image data")
    options = options or {}
    local outline_width = options.outline_width == nil and 3 or options.outline_width
    local glow_radius = options.glow_radius == nil and 18 or options.glow_radius
    local padding = options.padding == nil and math.ceil(math.max(outline_width, glow_radius)) or options.padding
    local glow_strength = options.glow_strength == nil and 0.7 or options.glow_strength
    local glow_falloff = options.glow_falloff == nil and math.max(1, glow_radius * 0.38) or options.glow_falloff
    local threshold = options.alpha_threshold == nil and 1 or options.alpha_threshold
    assert(finite(outline_width) and outline_width >= 0.5 and outline_width <= 32, "invalid outline width")
    assert(integer(glow_radius, 1, 48), "invalid glow radius")
    assert(integer(padding, math.ceil(math.max(outline_width, glow_radius)), 64), "padding must contain the outline and glow")
    assert(finite(glow_strength) and glow_strength >= 0 and glow_strength <= 1, "invalid glow strength")
    assert(finite(glow_falloff) and glow_falloff > 0 and glow_falloff <= 64, "invalid glow falloff")
    assert(integer(threshold, 1, 255), "invalid alpha threshold")

    local out_width, out_height = width + padding * 2, height + padding * 2
    local total = out_width * out_height
    local inside, distance = {}, {}
    for i = 1, total do
        inside[i], distance[i] = false, INF
    end

    for y = 0, height - 1 do
        for x = 0, width - 1 do
            local source_alpha = rgba:byte((y * width + x) * 4 + 4)
            if source_alpha >= threshold then
                local index = (y + padding) * out_width + x + padding + 1
                inside[index], distance[index] = true, 0
            end
        end
    end

    -- Forward chamfer pass.
    for y = 0, out_height - 1 do
        for x = 0, out_width - 1 do
            local i = y * out_width + x + 1
            if x > 0 then relax(distance, i, i - 1, 1) end
            if y > 0 then
                relax(distance, i, i - out_width, 1)
                if x > 0 then relax(distance, i, i - out_width - 1, SQRT2) end
                if x + 1 < out_width then relax(distance, i, i - out_width + 1, SQRT2) end
            end
        end
    end

    -- Backward chamfer pass.
    for y = out_height - 1, 0, -1 do
        for x = out_width - 1, 0, -1 do
            local i = y * out_width + x + 1
            if x + 1 < out_width then relax(distance, i, i + 1, 1) end
            if y + 1 < out_height then
                relax(distance, i, i + out_width, 1)
                if x + 1 < out_width then relax(distance, i, i + out_width + 1, SQRT2) end
                if x > 0 then relax(distance, i, i + out_width - 1, SQRT2) end
            end
        end
    end

    local outline_color = { color(options, "outline_color", { r = 0.18, g = 0.82, b = 1.0 }) }
    local glow_color = { color(options, "glow_color", { r = 0.12, g = 0.56, b = 1.0 }) }
    local outline = encode_layer(distance, inside, out_width, out_height, outline_color, function(d)
        return outline_width + 0.5 - d
    end)
    local glow = encode_layer(distance, inside, out_width, out_height, glow_color, function(d)
        if d > glow_radius then return 0 end
        return glow_strength * math.exp(-d / glow_falloff) * (1 - d / (glow_radius + 1))
    end)
    return outline, glow, out_width, out_height
end

return M
