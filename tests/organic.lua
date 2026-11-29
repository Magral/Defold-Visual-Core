local Jelly = require "visual_core.jelly_motion"
local Layout = require "visual_core.screen_layout"
local Geometry = require "visual_core.effect_geometry"
local Water = require "visual_core.water_motion"
local Motion = require "visual_core.organic_motion"

local function near(a, b)
    assert(math.abs(a - b) < 1e-9, tostring(a) .. " ~= " .. tostring(b))
end

local first, second = Jelly.new(0), Jelly.new(0)
first:step(1/60, -145, 0)
second:step(1/120, -145, 0)
second:step(1/120, -145, 0)
for _, key in ipairs({"angle", "clock", "strain_x", "strain_y", "lag_x", "lag_y", "speed"}) do
    near(first[key], second[key])
end
assert(first:turn() < 0)
first:step(5, 5000, -5000)
near(first.clock, 1/60 + .25)
assert(first.strain_x^2 + first.strain_y^2 <= .28^2 + 1e-9)
assert(first.lag_x^2 + first.lag_y^2 <= .14^2 + 1e-9)

local l, r, t, b = Layout.safe_bounds(200, 200, 100, 200,
    {inset_left=20, inset_right=10, inset_top=30, inset_bottom=-5}, 2, 3)
near(l, 12)
near(r, 93)
near(t, 167)
near(b, 3)
l, r, t, b = Layout.safe_bounds(200, 200, 100, 200, {inset_left=300, inset_top=300})
near(l, 50)
near(r, 50)
near(t, 100)
near(b, 100)

local x, y, len, angle = Geometry.segment(4, 0, 0, 0)
near(x, 2)
near(y, 0)
near(len, 4)
near(angle, math.pi)
assert(Geometry.segment(0, 0, .1, .1, .8) == nil)
near(Geometry.charge(.25, 1), .75)
near(Geometry.charge(2, 1), 0)

local scale, opacity
x, y, scale, opacity = Motion.absorption_pose(0, 0, 10, 2)
near(x, 10)
near(y, 0)
near(scale, 1)
near(opacity, 1)
x, y, scale, opacity = Motion.absorption_pose(1, 0, 10, 2)
near(x, 2)
near(y, 0)
near(scale, .04)
near(opacity, 0)
near(Motion.breathing_scale(0, 0), 1)
near(Motion.damage_shape(10), .965)

near(Water.wrap(112, 100, 10), 92)
near(Water.wrap(89, 100, 10), 109)
local vx, vy = Water.flow(0, 0, 0)
near(vx, 12)
near(vy, 12)

local enabled = {}
gui = {set_enabled = function(node, value) enabled[node] = value end}
local Pool = require "visual_core.gui_pool"
local allocation = 0
local group = Pool.new(function()
    allocation = allocation + 1
    return allocation
end)
local first_slot, second_slot = Pool.take(group), Pool.take(group)
Pool.finish(group)
assert(Pool.take(group) == first_slot)
Pool.finish(group)
assert(enabled[second_slot.node] == false)
Pool.take(group)
assert(Pool.take(group) == second_slot and enabled[second_slot.node] and allocation == 2)

hash = function(value) return value end
vmath = {vector4 = function(x, y, z, w) return {x=x or 0, y=y or 0, z=z or 0, w=w or 0} end}
local writes = {}
gui.set = function(_, key, value) writes[#writes + 1] = key; writes[key] = value end
gui.set_material = function(_, value) writes.material = value end
local Tissue = require "visual_core.tissue_motion"
local state = Tissue.attach({body={}}, 1, "body")
assert(writes.material == "tissue")
local spring = Jelly.new(0)
spring.phase, spring.wound_phase = 0, .25
Tissue.update(state, spring, 0, 0, 1, 1, 3, 4, .5, .4, "#204080", .2, 1, 3, 4, 1, false)
near(writes.tissue_contact.x, .6)
near(writes.tissue_contact.y, .8)
near(writes.tissue_pigment.z, 128 / 255)
near(writes.tissue_flow.z, 1.055)
assert(writes.tissue_wounds.y > 0)
local before = #writes
Tissue.update(state, spring, 0, 0, 1, 1, 3, 4, .5, .4, "#204080", .2, 1, 3, 4, 1, false)
assert(#writes - before == 5, "size and pigment uniforms should remain cached")
print("ORGANIC UNIT OK")
