local M = {}

function M.flow(x, y, time)
    time = time or 0
    return (math.sin(y * 0.0019 + time * 0.23)
        + math.cos(x * 0.0011 - y * 0.0008 - time * 0.12)) * 12,
        (math.cos(x * 0.0018 - time * 0.18)
        - math.sin(y * 0.001 + time * 0.11)) * 12
end

function M.wrap(position, center, half_extent)
    center = center or 0
    if type(half_extent) ~= "number" or half_extent <= 0 then
        return center
    end
    return center + (position - center + half_extent) % (half_extent * 2) - half_extent
end

return M
