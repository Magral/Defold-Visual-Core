-- RGBA buffer utilities. Compositing expects premultiplied-alpha input and output.
local M = {}

local function integer(value, low, high)
    return type(value) == "number" and value == value and value % 1 == 0
        and value >= low and value <= high
end

local function validate_buffer(rgba, width, height, label)
    assert(type(rgba) == "string", label .. " must be an RGBA string")
    assert(integer(width, 1, 4096) and integer(height, 1, 4096),
        label .. " dimensions must be integers in 1..4096")
    assert(#rgba == width * height * 4, label .. " has an invalid byte count")
end

local function byte(value)
    return math.floor(math.max(0, math.min(255, value)) + 0.5)
end

function M.premultiply(rgba, width, height)
    validate_buffer(rgba, width, height, "source")
    local pixels = {}
    for offset = 1, #rgba, 4 do
        local r, g, b, a = rgba:byte(offset, offset + 3)
        pixels[#pixels + 1] = string.char(
            byte(r * a / 255), byte(g * a / 255), byte(b * a / 255), a)
    end
    return table.concat(pixels)
end

function M.unpremultiply(rgba, width, height)
    validate_buffer(rgba, width, height, "source")
    local pixels = {}
    for offset = 1, #rgba, 4 do
        local r, g, b, a = rgba:byte(offset, offset + 3)
        if a == 0 then
            pixels[#pixels + 1] = string.char(0, 0, 0, 0)
        else
            pixels[#pixels + 1] = string.char(
                byte(r * 255 / a), byte(g * 255 / a), byte(b * 255 / a), a)
        end
    end
    return table.concat(pixels)
end

-- Source-over composition. Both buffers must already use premultiplied alpha.
function M.composite(background, background_width, background_height,
    foreground, foreground_width, foreground_height, offset_x, offset_y)
    validate_buffer(background, background_width, background_height, "background")
    validate_buffer(foreground, foreground_width, foreground_height, "foreground")
    offset_x, offset_y = offset_x or 0, offset_y or 0
    assert(integer(offset_x, -4096, 4096) and integer(offset_y, -4096, 4096),
        "composite offsets must be integers")

    local output = {}
    for y = 0, background_height - 1 do
        for x = 0, background_width - 1 do
            local destination = (y * background_width + x) * 4 + 1
            local r, g, b, a = background:byte(destination, destination + 3)
            local sx, sy = x - offset_x, y - offset_y
            if sx >= 0 and sx < foreground_width and sy >= 0 and sy < foreground_height then
                local source = (sy * foreground_width + sx) * 4 + 1
                local fr, fg, fb, fa = foreground:byte(source, source + 3)
                local inverse = 1 - fa / 255
                r = byte(fr + r * inverse)
                g = byte(fg + g * inverse)
                b = byte(fb + b * inverse)
                a = byte(fa + a * inverse)
            end
            output[#output + 1] = string.char(r, g, b, a)
        end
    end
    return table.concat(output)
end

-- Nearest-neighbour scaling preserves pixel-art edges.
function M.resize_nearest(rgba, width, height, output_width, output_height)
    validate_buffer(rgba, width, height, "source")
    assert(integer(output_width, 1, 4096) and integer(output_height, 1, 4096),
        "output dimensions must be integers in 1..4096")
    local output = {}
    for y = 0, output_height - 1 do
        local source_y = math.min(height - 1, math.floor(y * height / output_height))
        for x = 0, output_width - 1 do
            local source_x = math.min(width - 1, math.floor(x * width / output_width))
            local offset = (source_y * width + source_x) * 4 + 1
            output[#output + 1] = rgba:sub(offset, offset + 3)
        end
    end
    return table.concat(output)
end

function M.crop(rgba, width, height, x, y, crop_width, crop_height)
    validate_buffer(rgba, width, height, "source")
    assert(integer(x, 0, width - 1) and integer(y, 0, height - 1),
        "crop origin is outside the source")
    assert(integer(crop_width, 1, width - x) and integer(crop_height, 1, height - y),
        "crop dimensions exceed the source")
    local output = {}
    for row = y, y + crop_height - 1 do
        local first = (row * width + x) * 4 + 1
        local last = first + crop_width * 4 - 1
        output[#output + 1] = rgba:sub(first, last)
    end
    return table.concat(output), crop_width, crop_height
end

function M.alpha_bounds(rgba, width, height, threshold)
    validate_buffer(rgba, width, height, "source")
    threshold = threshold == nil and 0 or threshold
    assert(integer(threshold, 0, 255), "alpha threshold must be an integer in 0..255")
    local left, top, right, bottom
    for y = 0, height - 1 do
        for x = 0, width - 1 do
            local offset = (y * width + x) * 4 + 4
            if rgba:byte(offset) > threshold then
                left = left and math.min(left, x) or x
                top = top and math.min(top, y) or y
                right = right and math.max(right, x) or x
                bottom = bottom and math.max(bottom, y) or y
            end
        end
    end
    if not left then return nil end
    return left, top, right - left + 1, bottom - top + 1
end

return M
