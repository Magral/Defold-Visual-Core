-- Pure 2D-vector helpers. Coordinates are passed as numbers to avoid allocations.
local M = {}

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function coordinates(...)
    for index = 1, select("#", ...) do
        assert(finite(select(index, ...)), "vector coordinates must be finite")
    end
end

function M.length_squared(x, y)
    coordinates(x, y)
    return x * x + y * y
end

function M.length(x, y)
    return math.sqrt(M.length_squared(x, y))
end

-- Returns a unit vector and its original length. The zero vector stays zero.
function M.normalize(x, y)
    local magnitude = M.length(x, y)
    if magnitude == 0 then return 0, 0, 0 end
    return x / magnitude, y / magnitude, magnitude
end

-- Limits vector magnitude and also returns the original length.
function M.clamp_length(x, y, maximum)
    coordinates(x, y, maximum)
    assert(maximum >= 0, "maximum length must be non-negative")
    local magnitude = math.sqrt(x * x + y * y)
    if magnitude > maximum and magnitude > 0 then
        local scale = maximum / magnitude
        return x * scale, y * scale, magnitude
    end
    return x, y, magnitude
end

-- Moves by at most max_distance and returns remaining distance and arrival state.
function M.move_towards(x, y, target_x, target_y, max_distance)
    coordinates(x, y, target_x, target_y, max_distance)
    assert(max_distance >= 0, "max_distance must be non-negative")
    local dx, dy = target_x - x, target_y - y
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance <= max_distance or distance == 0 then
        return target_x, target_y, 0, true
    end
    local scale = max_distance / distance
    return x + dx * scale, y + dy * scale, distance - max_distance, false
end

function M.rotate(x, y, radians)
    coordinates(x, y, radians)
    local cosine, sine = math.cos(radians), math.sin(radians)
    return x * cosine - y * sine, x * sine + y * cosine
end

return M
