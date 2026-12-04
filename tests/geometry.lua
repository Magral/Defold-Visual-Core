local geometry = require "visual_core.geometry"
local function near(a, b, epsilon)
    assert(math.abs(a-b) <= (epsilon or 1e-8), tostring(a) .. " vs " .. tostring(b))
end
local x,y=geometry.cubic_bezier({0,0},{0,2},{2,2},{2,0},0)
near(x,0); near(y,0)
x,y=geometry.cubic_bezier({0,0},{0,2},{2,2},{2,0},0.5)
near(x,1); near(y,1.5)
x,y=geometry.cubic_bezier({0,0},{0,2},{2,2},{2,0},1)
near(x,2); near(y,0)
assert(not pcall(geometry.cubic_bezier,{0},{0,2},{2,2},{2,0},0.5))
assert(not pcall(geometry.cubic_bezier,{0,0},{0,2},{2,2},{2,0},1.1))
x,y=geometry.catmull_rom({-1,0},{0,0},{2,0},{3,0},0)
near(x,0); near(y,0)
x,y=geometry.catmull_rom({-1,0},{0,0},{2,0},{3,0},1)
near(x,2); near(y,0)
local pts={{0,0},{10,0},{10,10}}
local smooth=geometry.sample_catmull(pts,4)
assert(#smooth==18)
near(smooth[1],0); near(smooth[2],0)
near(smooth[#smooth-1],10); near(smooth[#smooth],10)
local closed=geometry.sample_catmull(pts,3,true)
assert(#closed==18)
assert(closed[1]~=closed[#closed-1] or closed[2]~=closed[#closed])
local route=geometry.route({{0,0},{10,0},{10,10}},5)
assert(#route==10)
near(route[1],0); near(route[2],0); near(route[3],5); near(route[4],0)
near(route[5],10); near(route[6],0); near(route[7],10); near(route[8],5)
near(route[9],10); near(route[10],10)
local loop=geometry.route({{0,0},{10,0},{10,10},{0,10}},5,true)
assert(#loop==16)
near(loop[1],0); near(loop[2],0); near(loop[#loop-1],0); near(loop[#loop],5)
local reuse={1,2,3,4,5}
assert(geometry.route({{0,0},{4,0}},2,false,reuse)==reuse and #reuse==6)
assert(not pcall(geometry.route,{{0,0},{0,0}},1))
assert(not pcall(geometry.route,{{0,0},{4,0}},0))
assert(not pcall(geometry.sample_catmull,{{0,0}},4))
near(geometry.distance_squared(1, 2, 4, 6), 25)
assert(geometry.point_in_circle(3, 4, 0, 0, 5))
assert(not geometry.point_in_circle(3.01, 4, 0, 0, 5))
assert(geometry.point_in_circle(2, 2, 2, 2, 0))
assert(geometry.circles_overlap(0, 0, 2, 4, 0, 2))
assert(not geometry.circles_overlap(0, 0, 2, 4.01, 0, 2))
local distance_squared, t = geometry.point_segment_distance_squared(1, 2, 0, 0, 4, 0)
near(distance_squared, 4); near(t, 0.25)
distance_squared, t = geometry.point_segment_distance_squared(3, 4, 0, 0, 0, 0)
near(distance_squared, 25); near(t, 0)
assert(geometry.segment_intersects_circle(-2, 0, 2, 0, 0, 0, 1))
assert(geometry.segment_intersects_circle(-2, 1, 2, 1, 0, 0, 1))
assert(not geometry.segment_intersects_circle(-2, 1.01, 2, 1.01, 0, 0, 1))
assert(geometry.segment_intersects_circle(0, 0, 0, 0, 0, 0, 0))
assert(geometry.circle_intersects_aabb(3, 1, 1, 0, 0, 2, 2))
assert(geometry.circle_intersects_aabb(2.5, 2.5, 0.71, 0, 0, 2, 2))
assert(not geometry.circle_intersects_aabb(2.5, 2.5, 0.7, 0, 0, 2, 2))
assert(not pcall(geometry.point_in_circle, 0, 0, 0, 0, -1))
assert(not pcall(geometry.circle_intersects_aabb, 0, 0, 1, 2, 0, 1, 2))


local targets = {
    {x=2,y=0,active=true},
    {x=-2,y=0,active=true},
    {x=0.5,y=0,active=false},
}
local nearest, nearest_squared = geometry.nearest_point(targets, 0, 0, 2)
assert(nearest == targets[3] and nearest_squared == 0.25)
nearest, nearest_squared = geometry.nearest_point(targets, 0, 0, 2,
    function(point) return point.active end)
assert(nearest == targets[1] and nearest_squared == 4) -- inclusive range, first wins ties
nearest, nearest_squared = geometry.nearest_point(targets, 0, 0, 1,
    function(point) return point.active end)
assert(nearest == nil and nearest_squared == nil)
assert(not pcall(geometry.nearest_point, targets, 0, 0, -1))
assert(not pcall(geometry.nearest_point, {{x=0}}, 0, 0))

print("Procedural geometry functional tests passed")
