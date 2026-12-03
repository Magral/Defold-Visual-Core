-- Static spatial grouping for visual scene data. This module owns no game entities.
local M = {}
local floor = math.floor
local function finite(n)
    return type(n) == "number" and n == n and math.abs(n) < math.huge
end
local function integer(n, low, high)
    return finite(n) and n % 1 == 0 and n >= low and n <= high
end
local function key(x, y)
    return tostring(x) .. ":" .. tostring(y)
end

function M.build(items, chunk_size, max_items)
    assert(type(items) == "table" and #items <= 65536, "expected up to 65536 visual records")
    assert(finite(chunk_size) and chunk_size > 0 and chunk_size <= 1e9, "invalid chunk size")
    if max_items == nil then max_items = 65536 end
    assert(integer(max_items, 0, 65536), "invalid visual item budget")
    assert(#items <= max_items, "visual item budget exceeded")
    local result = { chunk_size = chunk_size, count = #items, chunks = {}, ordered = {} }
    local seen = {}
    for i = 1, #items do
        local item = items[i]
        assert(type(item) == "table", "visual record must be a table")
        assert(integer(item.id, 1, 2147483647), "visual record requires an integer id")
        assert(finite(item.x) and math.abs(item.x) <= 1e9
            and finite(item.y) and math.abs(item.y) <= 1e9, "visual record coordinates out of bounds")
        assert(not seen[item.id], "duplicate visual record id")
        seen[item.id] = true
        local cx, cy = floor(item.x / chunk_size), floor(item.y / chunk_size)
        local k = key(cx, cy)
        local chunk = result.chunks[k]
        if not chunk then
            local min_x, min_y = cx * chunk_size, cy * chunk_size
            chunk = {
                x = cx, y = cy, key = k,
                min_x = min_x, min_y = min_y,
                max_x = min_x + chunk_size, max_y = min_y + chunk_size,
                center_x = min_x + chunk_size * 0.5,
                center_y = min_y + chunk_size * 0.5,
                items = {}, count = 0,
            }
            result.chunks[k] = chunk
            result.ordered[#result.ordered + 1] = chunk
        end
        chunk.count = chunk.count + 1
        chunk.items[chunk.count] = item
    end
    table.sort(result.ordered, function(a, b)
        if a.y ~= b.y then return a.y < b.y end
        return a.x < b.x
    end)
    for i = 1, #result.ordered do
        local chunk = result.ordered[i]
        table.sort(chunk.items, function(a, b) return a.id < b.id end)
    end
    return result
end

-- Returns chunks whose half-open world bounds intersect the inclusive view rectangle.
function M.visible(scene, x0, y0, x1, y1, out)
    assert(type(scene) == "table" and type(scene.ordered) == "table", "invalid chunk scene")
    assert(finite(x0) and finite(y0) and finite(x1) and finite(y1)
        and x0 <= x1 and y0 <= y1, "invalid view rectangle")
    out = out or {}
    for i = #out, 1, -1 do out[i] = nil end
    for i = 1, #scene.ordered do
        local chunk = scene.ordered[i]
        if x0 < chunk.max_x and x1 >= chunk.min_x
            and y0 < chunk.max_y and y1 >= chunk.min_y then
            out[#out + 1] = chunk
        end
    end
    return out, #out
end

-- Choose a numbered LOD from ascending maximum distances, or an impostor beyond its threshold.
function M.select_lod(distance, maximum_distances, impostor_distance)
    assert(finite(distance) and distance >= 0, "distance must be non-negative")
    assert(type(maximum_distances) == "table" and #maximum_distances >= 1
        and #maximum_distances <= 8, "expected 1..8 LOD distance bands")
    local previous = 0
    for i = 1, #maximum_distances do
        local maximum = maximum_distances[i]
        assert(finite(maximum) and maximum > previous, "LOD distances must be strictly ascending")
        previous = maximum
    end
    if impostor_distance ~= nil then
        assert(finite(impostor_distance) and impostor_distance >= previous,
            "impostor distance must follow the LOD bands")
        if distance >= impostor_distance then return "impostor" end
    end
    for i = 1, #maximum_distances do
        if distance <= maximum_distances[i] then return i end
    end
    return #maximum_distances + 1
end

return M
