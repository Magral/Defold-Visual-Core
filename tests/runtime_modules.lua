local Jelly = require "visual_core.jelly_motion"
local Layout = require "visual_core.screen_layout"
local Geometry = require "visual_core.effect_geometry"
local Water = require "visual_core.water_motion"
local Motion = require "visual_core.organic_motion"

local function near(a, b)
    assert(math.abs(a - b) < 1e-8, tostring(a) .. " ~= " .. tostring(b))
end

local first, second = Jelly.new(0), Jelly.new(0)
first:step(1 / 60, -145, 0)
second:step(1 / 120, -145, 0)
second:step(1 / 120, -145, 0)
for _, key in ipairs({ "angle", "clock", "strain_x", "strain_y", "lag_x", "lag_y", "speed" }) do
    near(first[key], second[key])
end
assert(first:turn() < 0)
first:step(5, 5000, -5000)
near(first.clock, 1 / 60 + 0.25)
assert(first.strain_x ^ 2 + first.strain_y ^ 2 <= 0.28 ^ 2 + 1e-8)
assert(first.lag_x ^ 2 + first.lag_y ^ 2 <= 0.14 ^ 2 + 1e-8)

local left, right, top, bottom = Layout.safe_bounds(200, 200, 100, 200,
    { inset_left = 20, inset_right = 10, inset_top = 30, inset_bottom = -5 }, 2, 3)
near(left, 12)
near(right, 93)
near(top, 167)
near(bottom, 3)
left, right, top, bottom = Layout.safe_bounds(200, 200, 100, 200,
    { inset_left = 300, inset_top = 300 })
near(left, 50)
near(right, 50)
near(top, 100)
near(bottom, 100)

local x, y, length, angle = Geometry.segment(4, 0, 0, 0)
near(x, 2)
near(y, 0)
near(length, 4)
near(angle, math.pi)
assert(Geometry.segment(0, 0, 0.1, 0.1, 0.8) == nil)
near(Geometry.charge(0.25, 1), 0.75)
near(Geometry.charge(2, 1), 0)
near(Geometry.charge(0, 0), 1)

near(Motion.absorption_pose(0, 0, 10, 2), 10)
local ax, ay, scale, opacity = Motion.absorption_pose(1, 0, 10, 2)
near(ax, 2)
near(ay, 0)
near(scale, 0.04)
near(opacity, 0)
near(Motion.breathing_scale(0, 0), 1)
near(Motion.damage_shape(10), 0.965)

near(Water.wrap(112, 100, 10), 92)
near(Water.wrap(89, 100, 10), 109)
near(Water.wrap(12, 7, 0), 7)
local vx, vy = Water.flow(0, 0, 0)
near(vx, 12)
near(vy, 12)

local enabled = {}
gui = { set_enabled = function(node, value) enabled[node] = value end }
local Pool = require "visual_core.gui_pool"
local allocation = 0
local group = Pool.new(function(_, index)
    allocation = allocation + 1
    return { id = index }
end, 2)
local first_slot, second_slot = Pool.take(group), Pool.take(group)
assert(first_slot.node.id == 1 and second_slot.node.id == 2)
assert(enabled[first_slot.node] == true and enabled[second_slot.node] == true)
assert(Pool.take(group) == nil)
near(Pool.capacity(group), 2)
Pool.finish(group)
assert(enabled[first_slot.node] == true and enabled[second_slot.node] == true)
assert(Pool.take(group) == first_slot)
Pool.finish(group)
assert(enabled[second_slot.node] == false, "unused slots should be hidden")
assert(Pool.take(group) == first_slot and Pool.take(group) == second_slot)
assert(enabled[second_slot.node] == true, "reused slots should be enabled")
assert(allocation == 2)
Pool.finish(group)
assert(not pcall(Pool.new, nil))

print("Visual Core runtime modules passed")
