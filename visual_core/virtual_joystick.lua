local M = {}

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

-- Convert a touch position to a normalized direction. Positive Y points up.
function M.direction(x, y, center_x, center_y, radius, deadzone)
    assert(finite(x) and finite(y) and finite(center_x) and finite(center_y),
        "joystick coordinates must be finite")
    assert(finite(radius) and radius > 0, "radius must be positive")
    deadzone = deadzone or 0
    assert(finite(deadzone) and deadzone >= 0 and deadzone < 1,
        "deadzone must be in [0, 1)")

    local dx, dy = (x - center_x) / radius, (y - center_y) / radius
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance <= deadzone then return 0, 0, 0 end
    local magnitude = math.min(1, (distance - deadzone) / (1 - deadzone))
    return dx / distance * magnitude, dy / distance * magnitude, magnitude
end

return M
