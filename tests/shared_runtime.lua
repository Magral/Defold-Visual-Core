local grid = require "visual_core.spatial_grid"
local metrics = require "visual_core.frame_metrics"
local g = grid.new(10, 4)
assert(grid.set(g, 9, -10, -10))
assert(grid.set(g, 1, 0, 0))
assert(grid.set(g, 5, 9, 9))
assert(grid.set(g, 3, 10, 10))
assert(not grid.set(g, 4, 0, 0))
local out = {}
local result, n = grid.query(g, -10, -10, 10, 10, out)
assert(result == out and n == 4 and table.concat(out,",") == "1,3,5,9")
assert(grid.set(g, 9, 0, 0))
assert(grid.set(g, 5, 8, 8))
grid.query(g, 0, 0, 0, 0, out)
assert(table.concat(out,",") == "1,9")
assert(grid.remove(g, 9) and not grid.remove(g, 9))
assert(g.count == 3 and not g.cells["-1:-1"])
grid.query(g, -1e9, -1e9, 1e9, 1e9, out)
assert(table.concat(out,",") == "1,3,5")
assert(not pcall(grid.query,g,2,0,1,1))
assert(not pcall(grid.set,g,1,0/0,0))
grid.clear(g)
assert(g.count == 0 and next(g.cells) == nil)
assert(not grid.set(grid.new(1,0),1,0,0))
-- Сопоставление индекса с прямым фильтром, включая перемещения.
g = grid.new(7, 100)
local points = {}
for i=1,100 do
    local x,y = (i*37)%201-100, (i*71)%201-100
    points[i]={x,y}; assert(grid.set(g,i,x,y))
end
for j=1,40 do
    local x0,y0 = (j*17)%201-100,(j*23)%201-100
    local x1,y1 = x0+31,y0+47
    local expected={}
    for i,p in ipairs(points) do
        if p[1]>=x0 and p[1]<=x1 and p[2]>=y0 and p[2]<=y1 then expected[#expected+1]=i end
    end
    grid.query(g,x0,y0,x1,y1,out)
    assert(table.concat(out,",")==table.concat(expected,","))
    local x,y=-j,j
    points[j]={x,y}; assert(grid.set(g,j,x,y))
end
local s = metrics.new(4)
assert(metrics.snapshot(s).count == 0)
assert(not metrics.push(s,0) and not metrics.push(s,0/0) and not metrics.push(s,math.huge))
for _,dt in ipairs({0.01,0.02,0.03,0.04,0.05}) do assert(metrics.push(s,dt)) end
local m=metrics.snapshot(s,30)
assert(m.count==4 and math.abs(m.mean_ms-35)<1e-8)
assert(math.abs(m.fps-1000/35)<1e-8)
assert(m.p50_ms==30 and m.p95_ms==50 and m.p99_ms==50 and m.max_ms==50)
assert(m.over_budget==2)
metrics.clear(s); assert(metrics.snapshot(s).count==0)
assert(metrics.push(s,1/60) and metrics.snapshot(s).over_budget==0)
assert(not pcall(metrics.new,0))
print("Shared runtime tests passed")
