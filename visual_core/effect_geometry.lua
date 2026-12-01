local M = {}

local function atan2(y, x)
    if math.atan2 then return math.atan2(y, x) end
    if x > 0 then return math.atan(y / x) end
    if x < 0 and y >= 0 then return math.atan(y / x) + math.pi end
    if x < 0 and y < 0 then return math.atan(y / x) - math.pi end
    if y > 0 then return math.pi * 0.5 end
    if y < 0 then return -math.pi * 0.5 end
    return 0
end

function M.segment(ax, ay, bx, by, minimum_length)
    local dx, dy = bx - ax, by - ay
    local length = math.sqrt(dx * dx + dy * dy)
    if length < (minimum_length or 0.001) then
        return nil
    end
    return ax + dx * 0.5, ay + dy * 0.5, length, atan2(dy, dx)
end

function M.charge(remaining, duration)
    if type(duration) ~= "number" or duration <= 0 then
        return 1
    end
    return 1 - math.max(0, math.min(1, (remaining or 0) / duration))
end

return M
