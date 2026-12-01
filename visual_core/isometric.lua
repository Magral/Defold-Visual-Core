-- Isometric grid projection, diamond picking and stable back-to-front ordering.
local M = {}

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function validate_grid(tile_width, tile_height, origin_x, origin_y, elevation)
    assert(finite(tile_width) and tile_width > 0, "tile width must be positive")
    assert(finite(tile_height) and tile_height > 0, "tile height must be positive")
    if origin_x == nil then origin_x = 0 end
    if origin_y == nil then origin_y = 0 end
    if elevation == nil then elevation = 0 end
    assert(finite(origin_x) and finite(origin_y) and finite(elevation),
        "isometric origin and elevation must be finite")
    return origin_x, origin_y, elevation
end

function M.project(tile_x, tile_y, tile_width, tile_height, origin_x, origin_y, elevation)
    assert(finite(tile_x) and finite(tile_y), "tile coordinates must be finite")
    origin_x, origin_y, elevation = validate_grid(
        tile_width, tile_height, origin_x, origin_y, elevation)
    return origin_x + (tile_x - tile_y) * tile_width * 0.5,
        origin_y - (tile_x + tile_y) * tile_height * 0.5 + elevation
end

function M.unproject(screen_x, screen_y, tile_width, tile_height, origin_x, origin_y, elevation)
    assert(finite(screen_x) and finite(screen_y), "screen coordinates must be finite")
    origin_x, origin_y, elevation = validate_grid(
        tile_width, tile_height, origin_x, origin_y, elevation)
    local horizontal = (screen_x - origin_x) / (tile_width * 0.5)
    local diagonal = (origin_y + elevation - screen_y) / (tile_height * 0.5)
    return (horizontal + diagonal) * 0.5, (diagonal - horizontal) * 0.5
end

-- Screen-space variant for GUI/canvas coordinates where Y increases downward.
-- Positive elevation still moves an object upward on screen.
function M.project_down(tile_x, tile_y, tile_width, tile_height, origin_x, origin_y, elevation)
    assert(finite(tile_x) and finite(tile_y), "tile coordinates must be finite")
    origin_x, origin_y, elevation = validate_grid(
        tile_width, tile_height, origin_x, origin_y, elevation)
    return origin_x + (tile_x - tile_y) * tile_width * 0.5,
        origin_y + (tile_x + tile_y) * tile_height * 0.5 - elevation
end

function M.unproject_down(screen_x, screen_y, tile_width, tile_height, origin_x, origin_y, elevation)
    assert(finite(screen_x) and finite(screen_y), "screen coordinates must be finite")
    origin_x, origin_y, elevation = validate_grid(
        tile_width, tile_height, origin_x, origin_y, elevation)
    local horizontal = (screen_x - origin_x) / (tile_width * 0.5)
    local diagonal = (screen_y - origin_y + elevation) / (tile_height * 0.5)
    return (horizontal + diagonal) * 0.5, (diagonal - horizontal) * 0.5
end

function M.diamond_contains(screen_x, screen_y, center_x, center_y, tile_width, tile_height)
    assert(finite(screen_x) and finite(screen_y) and finite(center_x) and finite(center_y),
        "diamond coordinates must be finite")
    validate_grid(tile_width, tile_height)
    local horizontal = math.abs(screen_x - center_x) / (tile_width * 0.5)
    local vertical = math.abs(screen_y - center_y) / (tile_height * 0.5)
    return horizontal + vertical <= 1
end

function M.depth_key(tile_x, tile_y)
    assert(finite(tile_x) and finite(tile_y), "tile coordinates must be finite")
    return tile_x + tile_y
end

-- Returns a new list in back-to-front order. Each item uses tile_x/tile_y
-- as its ground anchor; optional order resolves objects on the same depth row.
function M.sort(items)
    assert(type(items) == "table", "isometric items must be a table")
    local ordered = {}
    for index, item in ipairs(items) do
        assert(type(item) == "table", "invalid isometric item " .. index)
        local tile_x, tile_y = item.tile_x, item.tile_y
        local order = item.order == nil and 0 or item.order
        assert(finite(tile_x) and finite(tile_y), "isometric item requires finite tile_x/tile_y")
        assert(finite(order), "isometric item order must be finite")
        ordered[#ordered + 1] = {
            item = item,
            depth = tile_x + tile_y,
            order = order,
            index = index,
        }
    end
    table.sort(ordered, function(a, b)
        if a.depth ~= b.depth then return a.depth < b.depth end
        if a.order ~= b.order then return a.order < b.order end
        return a.index < b.index
    end)
    local result = {}
    for index, entry in ipairs(ordered) do
        result[index] = entry.item
    end
    return result
end

return M
