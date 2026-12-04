local M = {}
local MAX_CELLS = 1000000
local DX, DY = { 0, 1, 0, -1 }, { -1, 0, 1, 0 }

local function integer(value, minimum)
    return type(value) == "number" and value == value and value < math.huge
        and value % 1 == 0 and value >= minimum
end

local function validate(width, height, start_x, start_y, walkable, max_expansions)
    assert(integer(width, 1) and integer(height, 1)
        and width * height <= MAX_CELLS, "grid dimensions must contain 1–1000000 cells")
    assert(integer(start_x, 1) and start_x <= width
        and integer(start_y, 1) and start_y <= height,
        "start cell is outside the grid")
    assert(type(walkable) == "function", "walkable must be a function")
    if max_expansions == nil then max_expansions = width * height end
    assert(integer(max_expansions, 0) and max_expansions <= width * height,
        "max_expansions must be from 0 to the number of grid cells")
    return max_expansions
end

local function id_of(width, x, y)
    return (y - 1) * width + x
end

local function coordinates(width, id)
    local zero = id - 1
    return zero % width + 1, math.floor(zero / width) + 1
end

local function mark(visited, x, y)
    local row = visited[y]
    if not row then
        row = {}
        visited[y] = row
    end
    row[x] = true
end

local function has(visited, x, y)
    return visited[y] ~= nil and visited[y][x] == true
end

function M.flood_fill(width, height, start_x, start_y, walkable, max_expansions)
    max_expansions = validate(width, height, start_x, start_y, walkable, max_expansions)
    local visited = {}
    if not walkable(start_x, start_y) then return visited, 0, true end

    local queue = { id_of(width, start_x, start_y) }
    mark(visited, start_x, start_y)
    local discovered, head, expanded = 1, 1, 0

    while head <= #queue and expanded < max_expansions do
        local id = queue[head]
        head = head + 1
        expanded = expanded + 1
        local x, y = coordinates(width, id)
        for i = 1, 4 do
            local nx, ny = x + DX[i], y + DY[i]
            if nx >= 1 and nx <= width and ny >= 1 and ny <= height
                and not has(visited, nx, ny) and walkable(nx, ny) then
                mark(visited, nx, ny)
                discovered = discovered + 1
                queue[#queue + 1] = id_of(width, nx, ny)
            end
        end
    end

    return visited, discovered, head > #queue
end

function M.shortest_path(width, height, start_x, start_y,
        goal_x, goal_y, walkable, max_expansions)
    max_expansions = validate(width, height, start_x, start_y, walkable, max_expansions)
    assert(integer(goal_x, 1) and goal_x <= width
        and integer(goal_y, 1) and goal_y <= height, "goal cell is outside the grid")
    if not walkable(start_x, start_y) then return nil, 0, "blocked" end

    local start_id = id_of(width, start_x, start_y)
    local goal_id = id_of(width, goal_x, goal_y)
    if start_id == goal_id then return { { x = start_x, y = start_y } }, 1, "found" end

    local queue, parent = { start_id }, { [start_id] = 0 }
    local discovered, head, expanded = 1, 1, 0
    while head <= #queue and expanded < max_expansions do
        local id = queue[head]
        head = head + 1
        expanded = expanded + 1
        local x, y = coordinates(width, id)
        for i = 1, 4 do
            local nx, ny = x + DX[i], y + DY[i]
            if nx >= 1 and nx <= width and ny >= 1 and ny <= height then
                local next_id = id_of(width, nx, ny)
                if parent[next_id] == nil and walkable(nx, ny) then
                    parent[next_id] = id
                    discovered = discovered + 1
                    if next_id == goal_id then
                        local reverse, cursor = {}, goal_id
                        while cursor ~= 0 do
                            local px, py = coordinates(width, cursor)
                            reverse[#reverse + 1] = { x = px, y = py }
                            cursor = parent[cursor]
                        end
                        local path = {}
                        for index = #reverse, 1, -1 do
                            path[#path + 1] = reverse[index]
                        end
                        return path, discovered, "found"
                    end
                    queue[#queue + 1] = next_id
                end
            end
        end
    end

    if head <= #queue then return nil, discovered, "limit" end
    return nil, discovered, "unreachable"
end


function M.nearest_walkable(width, height, origin_x, origin_y, walkable, max_radius)
    assert(integer(width, 1) and integer(height, 1)
        and width * height <= MAX_CELLS, "grid dimensions must contain 1–1000000 cells")
    assert(integer(origin_x, 1) and origin_x <= width
        and integer(origin_y, 1) and origin_y <= height,
        "origin cell is outside the grid")
    assert(type(walkable) == "function", "walkable must be a function")
    if max_radius == nil then max_radius = math.max(width, height) end
    assert(integer(max_radius, 0) and max_radius <= math.max(width, height),
        "max_radius must be from 0 to the largest grid dimension")

    if walkable(origin_x, origin_y) then return origin_x, origin_y, 0 end

    for radius = 1, max_radius do
        local left, right = origin_x - radius, origin_x + radius
        local top, bottom = origin_y - radius, origin_y + radius
        local first_x, last_x = math.max(1, left), math.min(width, right)

        -- Visit the perimeter clockwise: top, right, bottom, then left.
        if top >= 1 then
            for x = first_x, last_x do
                if walkable(x, top) then return x, top, radius end
            end
        end
        if right <= width then
            for y = math.max(1, top + 1), math.min(height, bottom) do
                if walkable(right, y) then return right, y, radius end
            end
        end
        if bottom <= height then
            for x = last_x - 1, first_x, -1 do
                if walkable(x, bottom) then return x, bottom, radius end
            end
        end
        if left >= 1 then
            for y = math.min(height, bottom - 1), math.max(1, top + 1), -1 do
                if walkable(left, y) then return left, y, radius end
            end
        end
    end

    return nil, nil
end

return M
