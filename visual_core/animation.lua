local M = {}

-- Phase is expressed in cycles, period in seconds.
function M.pulse(time, period, phase)
    assert(period > 0, "expected a positive period")
    return 0.5 - 0.5 * math.cos(2 * math.pi * ((time % period) / period + (phase or 0)))
end

return M
