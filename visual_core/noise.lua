-- Deterministic 2D value, fractal, ridged and cellular noise.
-- Coordinates are continuous; optional periods make the field tileable.
local M = {}
local Random = require "visual_core.random"

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function clamp(value, low, high)
    return math.max(low, math.min(high, value))
end

local function smooth(value)
    return value * value * (3 - 2 * value)
end

local function validate_period(value, name)
    if value == nil then return nil end
    assert(finite(value) and value >= 1 and value % 1 == 0, name .. " must be a positive integer")
    return value
end

local function lattice(ix, iy, seed, period_x, period_y)
    if period_x then ix = ix % period_x end
    if period_y then iy = iy % period_y end
    local hash = Random.hash(seed, tostring(ix) .. ":" .. tostring(iy))
    return (hash - 1) / 2147483646
end

function M.value(x, y, seed, period_x, period_y)
    assert(finite(x) and finite(y) and finite(seed), "noise coordinates and seed must be finite")
    period_x = validate_period(period_x, "period_x")
    period_y = validate_period(period_y, "period_y")

    local ix, iy = math.floor(x), math.floor(y)
    local tx, ty = smooth(x - ix), smooth(y - iy)
    local a = lattice(ix, iy, seed, period_x, period_y)
    local b = lattice(ix + 1, iy, seed, period_x, period_y)
    local c = lattice(ix, iy + 1, seed, period_x, period_y)
    local d = lattice(ix + 1, iy + 1, seed, period_x, period_y)
    local top = a + (b - a) * tx
    local bottom = c + (d - c) * tx
    return top + (bottom - top) * ty
end

local function fractal(x, y, seed, options, ridged)
    options = options or {}
    assert(type(options) == "table", "noise options must be a table")
    local octaves = options.octaves or 4
    local frequency = options.frequency or 1
    local lacunarity = options.lacunarity or 2
    local persistence = options.persistence or 0.5
    local period_x = validate_period(options.period_x, "period_x")
    local period_y = validate_period(options.period_y, "period_y")
    assert(finite(octaves) and octaves >= 1 and octaves <= 8 and octaves % 1 == 0,
        "octaves must be an integer in 1..8")
    assert(finite(frequency) and frequency > 0, "frequency must be positive")
    assert(finite(lacunarity) and lacunarity >= 1, "lacunarity must be at least 1")
    assert(finite(persistence) and persistence >= 0 and persistence <= 1,
        "persistence must be in 0..1")

    local sum, total, amplitude = 0, 0, 1
    local current_frequency = frequency
    for octave = 1, octaves do
        local px = period_x and period_x * current_frequency or nil
        local py = period_y and period_y * current_frequency or nil
        if px then assert(px % 1 == 0, "period_x multiplied by frequency must be an integer") end
        if py then assert(py % 1 == 0, "period_y multiplied by frequency must be an integer") end
        local octave_seed = Random.hash(seed, "noise-octave-" .. tostring(octave))
        local sample = M.value(x * current_frequency, y * current_frequency,
            octave_seed, px, py)
        if ridged then sample = 1 - math.abs(sample * 2 - 1) end
        sum = sum + sample * amplitude
        total = total + amplitude
        amplitude = amplitude * persistence
        current_frequency = current_frequency * lacunarity
    end
    return total > 0 and clamp(sum / total, 0, 1) or 0
end

function M.fbm(x, y, seed, options)
    return fractal(x, y, seed, options, false)
end

function M.ridged(x, y, seed, options)
    return fractal(x, y, seed, options, true)
end

function M.cellular(x, y, seed, options)
    assert(finite(x) and finite(y) and finite(seed), "noise coordinates and seed must be finite")
    options = options or {}
    assert(type(options) == "table", "noise options must be a table")
    local jitter = options.jitter == nil and 0.85 or options.jitter
    assert(finite(jitter) and jitter >= 0 and jitter <= 1, "jitter must be in 0..1")
    local period_x = validate_period(options.period_x, "period_x")
    local period_y = validate_period(options.period_y, "period_y")
    local ix, iy = math.floor(x), math.floor(y)
    local nearest = math.huge

    for oy = -1, 1 do
        for ox = -1, 1 do
            local cx, cy = ix + ox, iy + oy
            local key_x = period_x and cx % period_x or cx
            local key_y = period_y and cy % period_y or cy
            local key = tostring(key_x) .. ":" .. tostring(key_y)
            local fx = (Random.hash(seed, key .. ":x") - 1) / 2147483646
            local fy = (Random.hash(seed, key .. ":y") - 1) / 2147483646
            local px = cx + 0.5 + (fx - 0.5) * jitter
            local py = cy + 0.5 + (fy - 0.5) * jitter
            local dx, dy = x - px, y - py
            nearest = math.min(nearest, dx * dx + dy * dy)
        end
    end

    return clamp(math.sqrt(nearest) / math.sqrt(2), 0, 1)
end

function M.warp(x, y, seed, amplitude, frequency)
    assert(finite(x) and finite(y) and finite(seed), "warp coordinates and seed must be finite")
    amplitude = amplitude == nil and 1 or amplitude
    frequency = frequency == nil and 1 or frequency
    assert(finite(amplitude) and amplitude >= 0, "warp amplitude must be non-negative")
    assert(finite(frequency) and frequency > 0, "warp frequency must be positive")
    local seed_x = Random.hash(seed, "domain-warp-x")
    local seed_y = Random.hash(seed, "domain-warp-y")
    local dx = M.value(x * frequency + 19.17, y * frequency - 7.31, seed_x) * 2 - 1
    local dy = M.value(x * frequency - 43.11, y * frequency + 29.73, seed_y) * 2 - 1
    return x + dx * amplitude, y + dy * amplitude
end

return M
