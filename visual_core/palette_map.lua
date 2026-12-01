-- Exact RGB palette remapping for pixel-art sprites; source alpha is preserved.
local M = {}
local MAX_DIMENSION = 2048
local MAX_PALETTE = 64

local function integer(value, low, high)
    return type(value) == "number" and value == value and value % 1 == 0
        and value >= low and value <= high
end

local function color_channels(color, index, palette_name)
    assert(type(color) == "table", palette_name .. " color " .. index .. " must be a table")
    local r, g, b = color.r, color.g, color.b
    assert(integer(r, 0, 255) and integer(g, 0, 255) and integer(b, 0, 255),
        palette_name .. " color " .. index .. " channels must be integers in 0..255")
    return r, g, b
end

local function color_key(r, g, b)
    return r * 65536 + g * 256 + b
end

function M.remap(rgba, width, height, source_palette, target_palette)
    assert(type(rgba) == "string", "RGBA image must be a string")
    assert(integer(width, 1, MAX_DIMENSION) and integer(height, 1, MAX_DIMENSION),
        "image dimensions must be integers in 1..2048")
    assert(#rgba == width * height * 4, "RGBA image has an invalid byte count")
    assert(type(source_palette) == "table" and type(target_palette) == "table",
        "source and target palettes must be tables")
    local count = #source_palette
    assert(count >= 1 and count <= MAX_PALETTE, "palette size must be 1..64")
    assert(#target_palette == count, "source and target palettes must have equal sizes")

    local lookup = {}
    for index = 1, count do
        local sr, sg, sb = color_channels(source_palette[index], index, "source")
        local tr, tg, tb = color_channels(target_palette[index], index, "target")
        local key = color_key(sr, sg, sb)
        assert(lookup[key] == nil, "source palette contains duplicate RGB colors")
        lookup[key] = string.char(tr, tg, tb)
    end

    local output = {}
    local changed = 0
    for offset = 1, #rgba, 4 do
        local r, g, b, alpha = rgba:byte(offset, offset + 3)
        local replacement = alpha > 0 and lookup[color_key(r, g, b)] or nil
        if replacement then
            local nr, ng, nb = replacement:byte(1, 3)
            if nr ~= r or ng ~= g or nb ~= b then
                changed = changed + 1
            end
            output[#output + 1] = replacement .. string.char(alpha)
        else
            output[#output + 1] = rgba:sub(offset, offset + 3)
        end
    end

    return table.concat(output), changed
end

return M
