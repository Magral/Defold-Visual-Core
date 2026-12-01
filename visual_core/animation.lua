local M = {}

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function M.clamp(value, minimum, maximum)
    assert(finite(value) and finite(minimum) and finite(maximum) and maximum >= minimum,
        "invalid clamp arguments")
    return math.max(minimum, math.min(maximum, value))
end

function M.lerp(first, second, amount)
    assert(finite(first) and finite(second) and finite(amount), "lerp arguments must be finite")
    return first + (second - first) * amount
end

function M.smoothstep(edge0, edge1, value)
    assert(finite(edge0) and finite(edge1) and finite(value) and edge1 > edge0,
        "smoothstep expects increasing finite edges")
    local t = M.clamp((value - edge0) / (edge1 - edge0), 0, 1)
    return t * t * (3 - 2 * t)
end

function M.ease_in_out(value)
    local t = M.clamp(value, 0, 1)
    return t * t * (3 - 2 * t)
end

-- Frame-rate independent exponential damping.
function M.damp(current, target, rate, dt)
    assert(finite(current) and finite(target) and finite(rate) and rate >= 0
        and finite(dt) and dt >= 0, "invalid damping arguments")
    return current + (target - current) * (1 - math.exp(-rate * dt))
end

-- Phase is expressed in cycles, period in seconds.
function M.pulse(time, period, phase)
    assert(finite(time) and finite(period) and period > 0, "expected a positive period")
    phase = phase or 0
    assert(finite(phase), "phase must be finite")
    return 0.5 - 0.5 * math.cos(2 * math.pi * ((time % period) / period + phase))
end

return M
