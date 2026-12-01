-- Packs scalar or per-pixel material channels into a linear RGBA8 surface map.
local M = {}
local MAX_DIMENSION = 512

local DEFAULTS = {
    specular = 0.0,
    roughness = 1.0,
    ao = 1.0,
    emission = 0.0,
}

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function sample(channel, index, default, name)
    if channel == nil then
        return default
    end
    local value = type(channel) == "table" and channel[index] or channel
    assert(finite(value) and value >= 0.0 and value <= 1.0,
        "invalid surface map channel: " .. name)
    return value
end

function M.pack(width, height, channels)
    assert(finite(width) and width % 1 == 0 and width >= 1 and width <= MAX_DIMENSION
        and finite(height) and height % 1 == 0 and height >= 1 and height <= MAX_DIMENSION,
        "invalid surface map dimensions")
    channels = channels or {}
    assert(type(channels) == "table", "surface map channels must be a table")

    local count = width * height
    for name in pairs(DEFAULTS) do
        local channel = channels[name]
        if type(channel) == "table" then
            assert(#channel == count, "surface map channel size mismatch: " .. name)
        elseif channel ~= nil then
            assert(finite(channel) and channel >= 0.0 and channel <= 1.0,
                "invalid surface map channel: " .. name)
        end
    end

    local rows = {}
    for y = 1, height do
        local row = {}
        for x = 1, width do
            local index = (y - 1) * width + x
            row[x] = string.char(
                math.floor(sample(channels.specular, index, DEFAULTS.specular, "specular") * 255 + 0.5),
                math.floor(sample(channels.roughness, index, DEFAULTS.roughness, "roughness") * 255 + 0.5),
                math.floor(sample(channels.ao, index, DEFAULTS.ao, "ao") * 255 + 0.5),
                math.floor(sample(channels.emission, index, DEFAULTS.emission, "emission") * 255 + 0.5)
            )
        end
        rows[y] = table.concat(row)
    end
    return table.concat(rows)
end

function M.neutral(width, height)
    return M.pack(width, height, {})
end

return M
