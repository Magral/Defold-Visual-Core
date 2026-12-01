-- Deterministic pixel-art surface decals with premultiplied RGBA output.
local M = {}
local MOD = 2147483647
local TAU = math.pi * 2

local palettes = {
    stone = { dark={35,39,47}, mid={88,96,106}, light={151,160,164}, accent={205,191,160} },
    soil = { dark={51,33,23}, mid={112,75,47}, light={169,126,78}, accent={222,180,112} },
    forest = { dark={22,53,39}, mid={47,108,66}, light={91,163,91}, accent={171,211,119} },
    ice = { dark={29,62,88}, mid={66,126,160}, light={137,194,216}, accent={219,244,250} },
    arcane = { dark={38,25,72}, mid={88,57,145}, light={158,112,220}, accent={232,199,255} },
    organic = { dark={18,49,42}, mid={43,112,83}, light={101,177,128}, accent={194,232,159} },
}
local kinds = {
    crack=true, rune=true, scorch=true, moss=true, puddle=true, footprints=true,
}

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function integer(value, low, high)
    return finite(value) and value % 1 == 0 and value >= low and value <= high
end

local function clamp(value, low, high)
    return math.max(low, math.min(high, value))
end

local function byte(value)
    return math.floor(clamp(value, 0, 255) + 0.5)
end

local function random(state)
    state.value = state.value * 48271 % MOD
    return state.value / MOD
end

local function hash(x, y, seed)
    local n = (x * 374761 + y * 668265 + seed * 127412) % 65521
    n = (n * n + 8191 * n + 131) % 65521
    return n / 65520
end

function M.rasterize(kind, seed, width, height, options)
    assert(type(kind) == "string" and kinds[kind], "unknown decal kind")
    assert(integer(seed, -2147483648, 2147483647), "invalid decal seed")
    assert(integer(width, 16, 256) and integer(height, 16, 256), "invalid decal dimensions")
    options = options or {}
    assert(type(options) == "table", "decal options must be a table")
    local palette = assert(palettes[options.palette or "stone"], "unknown decal palette")
    local opacity = options.opacity == nil and 0.9 or options.opacity
    local roughness = options.roughness == nil and 0.45 or options.roughness
    local detail = options.detail == nil and 3 or options.detail
    assert(finite(opacity) and opacity >= 0 and opacity <= 1, "invalid decal opacity")
    assert(finite(roughness) and roughness >= 0 and roughness <= 1, "invalid decal roughness")
    assert(integer(detail, 1, 4), "decal detail must be 1..4")

    local rng = { value = math.floor(seed) % (MOD - 1) + 1 }
    local pixels = {}
    local transparent = string.char(0, 0, 0, 0)
    for index = 1, width * height do pixels[index] = transparent end

    local function put(x, y, color, alpha)
        x, y = math.floor(x), math.floor(y)
        if x < 0 or x >= width or y < 0 or y >= height then return end
        local a = clamp(alpha * opacity, 0, 1)
        if a <= 0 then return end
        local index = y * width + x + 1
        local old_r, old_g, old_b, old_a = pixels[index]:byte(1, 4)
        local inverse = 1 - a
        pixels[index] = string.char(
            byte(color[1] * a + old_r * inverse),
            byte(color[2] * a + old_g * inverse),
            byte(color[3] * a + old_b * inverse),
            byte(a * 255 + old_a * inverse))
    end

    local function line(x1, y1, x2, y2, thickness, color, alpha)
        local dx, dy = x2 - x1, y2 - y1
        local steps = math.max(1, math.ceil(math.max(math.abs(dx), math.abs(dy)) * 1.5))
        local radius = math.max(0.55, thickness * 0.5)
        for step = 0, steps do
            local t = step / steps
            local cx, cy = x1 + dx * t, y1 + dy * t
            for py = math.floor(cy - radius), math.ceil(cy + radius) do
                for px = math.floor(cx - radius), math.ceil(cx + radius) do
                    local ox, oy = px + 0.5 - cx, py + 0.5 - cy
                    if ox * ox + oy * oy <= radius * radius + 0.2 then
                        put(px, py, color, alpha)
                    end
                end
            end
        end
    end

    local function ellipse(cx, cy, rx, ry, color, alpha, rotation, edge_roughness)
        rotation = rotation or 0
        edge_roughness = edge_roughness == nil and roughness or edge_roughness
        local cosine, sine = math.cos(rotation), math.sin(rotation)
        local extent_x = math.sqrt(rx * rx * cosine * cosine + ry * ry * sine * sine)
        local extent_y = math.sqrt(rx * rx * sine * sine + ry * ry * cosine * cosine)
        for py = math.floor(cy - extent_y - 1), math.ceil(cy + extent_y + 1) do
            for px = math.floor(cx - extent_x - 1), math.ceil(cx + extent_x + 1) do
                local dx, dy = px + 0.5 - cx, py + 0.5 - cy
                local u = (dx * cosine + dy * sine) / rx
                local v = (-dx * sine + dy * cosine) / ry
                local distance = u * u + v * v
                local edge = 1 + (hash(px, py, seed) - 0.5) * edge_roughness * 0.24
                if distance <= edge then
                    local shade = distance > 0.78 and 0.78 or 1
                    put(px, py, color, alpha * shade)
                end
            end
        end
    end

    local function crack_path(x, y, angle, length, segments, thickness)
        for index = 1, segments do
            angle = angle + (random(rng) - 0.5) * 0.9
            local step = length * (0.095 + random(rng) * 0.105)
            local nx = clamp(x + math.cos(angle) * step, 2, width - 3)
            local ny = clamp(y + math.sin(angle) * step, 2, height - 3)
            line(x, y, nx, ny, thickness, palette.dark, 0.96)
            line(x, y, nx, ny, math.max(0.7, thickness * 0.38), palette.light, 0.72)
            if index % 2 == 0 and index < segments then
                local branch_angle = angle + (random(rng) < 0.5 and -1 or 1) * (0.55 + random(rng) * 0.55)
                local branch_length = step * (0.45 + random(rng) * 0.35)
                local bx = clamp(nx + math.cos(branch_angle) * branch_length, 1, width - 2)
                local by = clamp(ny + math.sin(branch_angle) * branch_length, 1, height - 2)
                line(nx, ny, bx, by, math.max(1, thickness * 0.58), palette.dark, 0.9)
            end
            x, y = nx, ny
        end
    end

    local function draw_crack()
        local cx, cy = width * (0.42 + random(rng) * 0.16), height * (0.42 + random(rng) * 0.16)
        crack_path(cx, cy, random(rng) * TAU, math.min(width, height), 5 + detail * 2, 2.4)
        if detail >= 3 then
            crack_path(cx + (random(rng) - 0.5) * 8, cy + (random(rng) - 0.5) * 8,
                random(rng) * TAU, math.min(width, height) * 0.62, 3 + detail, 1.6)
        end
    end

    local function draw_rune()
        local cx, cy = width * 0.5, height * 0.5
        local radius = math.min(width, height) * 0.34
        local phase = random(rng) * TAU
        for arc = 0, 3 do
            local start = phase + arc * TAU / 4 + 0.12
            local finish = start + TAU / 4 - 0.24
            local steps = 7 + detail * 2
            local px, py
            for index = 0, steps do
                local angle = start + (finish - start) * index / steps
                local x, y = cx + math.cos(angle) * radius, cy + math.sin(angle) * radius
                if px then line(px, py, x, y, 1.7, palette.accent, 0.92) end
                px, py = x, y
            end
        end
        for index = 0, 7 do
            local angle = phase + index * TAU / 8
            local inner = radius * 0.56
            local outer = radius * (0.86 + random(rng) * 0.08)
            local x1, y1 = cx + math.cos(angle) * inner, cy + math.sin(angle) * inner
            local x2, y2 = cx + math.cos(angle) * outer, cy + math.sin(angle) * outer
            line(x1, y1, x2, y2, 1.8, palette.light, 0.9)
            if index % 2 == 0 then
                local branch = angle + (random(rng) < 0.5 and -0.5 or 0.5)
                line(x1, y1, cx + math.cos(branch) * radius * 0.72,
                    cy + math.sin(branch) * radius * 0.72, 1.2, palette.accent, 0.82)
            end
        end
        local r = radius * 0.22
        line(cx, cy - r, cx + r, cy, 1.8, palette.accent, 0.95)
        line(cx + r, cy, cx, cy + r, 1.8, palette.accent, 0.95)
        line(cx, cy + r, cx - r, cy, 1.8, palette.accent, 0.95)
        line(cx - r, cy, cx, cy - r, 1.8, palette.accent, 0.95)
    end

    local function draw_scorch()
        local cx = width * (0.43 + random(rng) * 0.14)
        local cy = height * (0.43 + random(rng) * 0.14)
        local radius = math.min(width, height)
        ellipse(cx, cy, radius * 0.34, radius * 0.25, palette.dark, 0.55, random(rng) * TAU)
        ellipse(cx + 1, cy - 1, radius * 0.25, radius * 0.18, palette.mid, 0.52, random(rng) * TAU)
        ellipse(cx, cy, radius * 0.13, radius * 0.095, palette.dark, 0.55, 0)
        for index = 1, 8 + detail * 7 do
            local angle = random(rng) * TAU
            local distance = radius * (0.18 + random(rng) * 0.26)
            local x, y = cx + math.cos(angle) * distance, cy + math.sin(angle) * distance * 0.7
            local size = 0.7 + random(rng) * 1.7
            ellipse(x, y, size, size * 0.7, palette.dark, 0.42, 0, 0.2)
        end
    end

    local function draw_moss()
        local radius = math.min(width, height)
        for index = 1, 3 + detail do
            local cx = width * (0.2 + random(rng) * 0.6)
            local cy = height * (0.2 + random(rng) * 0.6)
            local rx = radius * (0.055 + random(rng) * 0.075)
            local ry = rx * (0.55 + random(rng) * 0.55)
            ellipse(cx, cy, rx * 1.35, ry * 1.35, palette.dark, 0.5, random(rng) * TAU)
            ellipse(cx, cy, rx, ry, palette.mid, 0.82, random(rng) * TAU)
            ellipse(cx - rx * 0.18, cy - ry * 0.2, rx * 0.48, ry * 0.45, palette.light, 0.72)
            put(cx - rx * 0.22, cy - ry * 0.22, palette.accent, 0.85)
        end
    end

    local function draw_puddle()
        local cx = width * (0.46 + random(rng) * 0.08)
        local cy = height * (0.46 + random(rng) * 0.08)
        local rx, ry = width * 0.34, height * 0.23
        local rotation = (random(rng) - 0.5) * 0.45
        ellipse(cx, cy, rx, ry, palette.dark, 0.74, rotation, 0.85)
        ellipse(cx, cy, rx * 0.9, ry * 0.82, palette.mid, 0.78, rotation, 0.7)
        ellipse(cx - rx * 0.1, cy - ry * 0.2, rx * 0.56, ry * 0.34, palette.light, 0.42, rotation, 0.55)
        line(cx - rx * 0.48, cy - ry * 0.32, cx - rx * 0.08, cy - ry * 0.48,
            1.4, palette.accent, 0.78)
        line(cx - rx * 0.02, cy - ry * 0.48, cx + rx * 0.28, cy - ry * 0.4,
            1.1, palette.accent, 0.64)
    end

    local function draw_footprint(cx, cy, angle, scale)
        local function rotated(x, y)
            return cx + x * math.cos(angle) - y * math.sin(angle),
                cy + x * math.sin(angle) + y * math.cos(angle)
        end
        local heel_x, heel_y = rotated(0, 2.8 * scale)
        ellipse(heel_x, heel_y, 2.5 * scale, 3.2 * scale, palette.dark, 0.72, angle, 0.12)
        local toe_x, toe_y = rotated(0, -2.4 * scale)
        ellipse(toe_x, toe_y, 3.0 * scale, 3.0 * scale, palette.mid, 0.68, angle, 0.12)
        for toe = -1, 1 do
            local x, y = rotated(toe * 1.8 * scale, -4.1 * scale)
            ellipse(x, y, 1.0 * scale, 1.2 * scale, palette.light, 0.72, angle, 0.05)
        end
    end

    local function draw_footprints()
        local cx = width * (0.46 + random(rng) * 0.08)
        local cy = height * (0.46 + random(rng) * 0.08)
        local angle = (random(rng) - 0.5) * 0.55
        draw_footprint(cx - 4.2, cy - 3.8, angle, 1.0)
        draw_footprint(cx + 4.5, cy + 4.1, angle + 0.08, 0.88)
    end

    if kind == "crack" then draw_crack()
    elseif kind == "rune" then draw_rune()
    elseif kind == "scorch" then draw_scorch()
    elseif kind == "moss" then draw_moss()
    elseif kind == "puddle" then draw_puddle()
    elseif kind == "footprints" then draw_footprints()
    end

    return table.concat(pixels), width, height
end

return M
