-- Точечный пространственный индекс; не хранит игровые сущности.
local M = {}
local floor, abs = math.floor, math.abs
local function number(v, lo, hi)
    assert(type(v) == "number" and v >= lo and v <= hi, "number out of bounds")
    return v
end
local function integer(v, lo, hi)
    number(v, lo, hi)
    assert(v == floor(v), "integer required")
    return v
end
local function coords(x, y)
    number(x, -1e9, 1e9)
    number(y, -1e9, 1e9)
end
local function key(x, y)
    return tostring(x == 0 and 0 or x) .. ":" .. tostring(y == 0 and 0 or y)
end
local function cell(g, x, y)
    return key(floor(x / g.size), floor(y / g.size))
end
function M.new(cell_size, capacity)
    number(cell_size, 0.001, 1e9)
    integer(capacity, 0, 65536)
    return {size=cell_size, capacity=capacity, count=0, items={}, cells={}}
end
local function detach(g, id, item)
    local bucket = g.cells[item.key]
    bucket.ids[id] = nil
    bucket.count = bucket.count - 1
    if bucket.count == 0 then g.cells[item.key] = nil end
end
-- true при добавлении/перемещении, false при заполненном индексе.
function M.set(g, id, x, y)
    integer(id, 1, 2147483647)
    coords(x, y)
    local item = g.items[id]
    local k = cell(g, x, y)
    if item then
        if item.key == k then item.x, item.y = x, y; return true end
        detach(g, id, item)
    else
        if g.count == g.capacity then return false end
        item = {}
        g.items[id] = item
        g.count = g.count + 1
    end
    local bucket = g.cells[k]
    if not bucket then bucket = {ids={},count=0}; g.cells[k] = bucket end
    bucket.ids[id] = true
    bucket.count = bucket.count + 1
    item.x, item.y, item.key = x, y, k
    return true
end
function M.remove(g, id)
    local item = g.items[id]
    if not item then return false end
    detach(g, id, item)
    g.items[id] = nil
    g.count = g.count - 1
    return true
end
function M.clear(g)
    g.items, g.cells, g.count = {}, {}, 0
end
-- Включительные границы. Результат отсортирован по ID.
-- Большие области используют ограниченный проход по зарегистрированным точкам.
function M.query(g, x0, y0, x1, y1, out)
    coords(x0, y0); coords(x1, y1)
    assert(x0 <= x1 and y0 <= y1, "invalid rectangle")
    out = out or {}
    for i = #out, 1, -1 do out[i] = nil end
    local function add(id, item)
        if item.x >= x0 and item.x <= x1 and item.y >= y0 and item.y <= y1 then
            out[#out+1] = id
        end
    end
    local ax, ay = floor(x0/g.size), floor(y0/g.size)
    local bx, by = floor(x1/g.size), floor(y1/g.size)
    local nx, ny = bx-ax+1, by-ay+1
    if nx > 4096 or ny > 4096/nx then
        for id, item in pairs(g.items) do add(id, item) end
    else
        for cy = ay, by do
            for cx = ax, bx do
                local bucket = g.cells[key(cx,cy)]
                if bucket then
                    for id in pairs(bucket.ids) do add(id, g.items[id]) end
                end
            end
        end
    end
    table.sort(out)
    return out, #out
end
return M
