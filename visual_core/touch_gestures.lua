local M = {}

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function distance(a, b)
    local dx, dy = a.x - b.x, a.y - b.y
    return math.sqrt(dx * dx + dy * dy)
end

function M.new(options)
    options = options or {}
    local tap_time = options.tap_time or 0.28
    local tap_distance = options.tap_distance or 12
    local swipe_distance = options.swipe_distance or 28
    assert(finite(tap_time) and tap_time >= 0, "tap_time must be non-negative")
    assert(finite(tap_distance) and tap_distance >= 0, "tap_distance must be non-negative")
    assert(finite(swipe_distance) and swipe_distance > 0, "swipe_distance must be positive")
    return { touches = {}, tap_time = tap_time, tap_distance = tap_distance,
        swipe_distance = swipe_distance, pinch_distance = nil }
end

-- Feed Defold touch phases ("began", "moved", "ended", "cancelled").
-- Returns a gesture record or nil. Pinch records include scale and center.
function M.feed(state, phase, id, x, y, time)
    assert(finite(x) and finite(y) and finite(time), "touch values must be finite")
    assert(phase == "began" or phase == "moved" or phase == "ended" or phase == "cancelled",
        "unknown touch phase")
    if phase == "began" then
        if state.touches[id] then return nil end
        state.touches[id] = { x = x, y = y, start_x = x, start_y = y, start_time = time }
        local first, second
        for _, touch in pairs(state.touches) do
            if not first then first = touch elseif not second then second = touch end
        end
        if first and second then state.pinch_distance = math.max(distance(first, second), 1e-6) end
        return nil
    end

    local touch = state.touches[id]
    if not touch then return nil end
    if phase == "moved" then
        local old_x, old_y = touch.x, touch.y
        touch.x, touch.y = x, y
        local active, n = nil, 0
        for _, item in pairs(state.touches) do active = item; n = n + 1 end
        if n == 2 and state.pinch_distance then
            local a, b
            for _, item in pairs(state.touches) do
                if not a then a = item else b = item end
            end
            local current = math.max(distance(a, b), 1e-6)
            return { type = "pinch", scale = current / state.pinch_distance,
                center_x = (a.x + b.x) * 0.5, center_y = (a.y + b.y) * 0.5 }
        end
        return nil
    end

    if phase == "cancelled" then
        state.touches[id] = nil
        state.pinch_distance = nil
        return { type = "cancel", id = id }
    end
    assert(phase == "ended", "unknown touch phase")
    local dx, dy = x - touch.start_x, y - touch.start_y
    local elapsed = math.max(0, time - touch.start_time)
    state.touches[id] = nil
    state.pinch_distance = nil
    local moved = math.sqrt(dx * dx + dy * dy)
    if elapsed <= state.tap_time and moved <= state.tap_distance then
        return { type = "tap", id = id, x = x, y = y }
    end
    if moved >= state.swipe_distance then
        return { type = "swipe", id = id, dx = dx, dy = dy,
            x = x, y = y, duration = elapsed }
    end
    return nil
end

return M
