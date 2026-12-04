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
local ObjectPool = require "visual_core.object_pool"
local AudioVoices = require "visual_core.audio_voices"
local GridSearch = require "visual_core.grid_search"
local FixedStep = require "visual_core.fixed_step"
local Random = require "visual_core.random"
local Vector2 = require "visual_core.vector2"
local SaveSlots = require "visual_core.save_slots"

local weighted_entries = {
    { id = "never", chance = 0 },
    { id = "common", chance = 0.75 },
    { id = "rare", chance = 0.25 },
}
local weighted_a, weighted_b = Random.new(712), Random.new(712)
for _ = 1, 32 do
    local entry_a, index_a = weighted_a:weighted_pick(weighted_entries, "chance")
    local entry_b, index_b = weighted_b:weighted_pick(weighted_entries, "chance")
    assert(index_a == index_b and entry_a.id == entry_b.id, "weighted selection should be deterministic")
    assert(index_a ~= 1 and (index_a == 2 or index_a == 3), "zero-weight entry must never be selected")
end
local selected, selected_index = Random.new(19):weighted_pick({
    { id = "first", weight = 0 }, { id = "second", weight = 3 },
})
assert(selected.id == "second" and selected_index == 2)
assert(not pcall(function() Random.new(1):weighted_pick({ { weight = 0 }, { weight = 0 } }) end))
assert(not pcall(function() Random.new(1):weighted_pick({ { weight = -1 } }) end))
assert(not pcall(function() Random.new(1):weighted_pick({ { chance = 1 } }, "weight") end))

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

local made, prepared = 0, 0
local objects = ObjectPool.new(function()
    made = made + 1
    return { id = made }
end, 2, function(object)
    prepared = prepared + 1
    object.value = nil
end)
local object_a, object_b = ObjectPool.take(objects), ObjectPool.take(objects)
assert(object_a.id == 1 and object_b.id == 2)
object_a.value = "stale"
assert(ObjectPool.take(objects) == nil)
assert(made == 2 and prepared == 2)
local created, leased, available = ObjectPool.stats(objects)
assert(created == 2 and leased == 2 and available == 0)
assert(ObjectPool.release(objects, object_a))
assert(not ObjectPool.release(objects, object_a))
assert(not ObjectPool.release(objects, {}))
local reused = ObjectPool.take(objects)
assert(reused == object_a and reused.value == nil)
assert(made == 2 and prepared == 3)
assert(ObjectPool.release(objects, reused))
assert(ObjectPool.release(objects, object_b))
created, leased, available = ObjectPool.stats(objects)
assert(created == 2 and leased == 0 and available == 2)
assert(not pcall(ObjectPool.new, nil, 1))
assert(not pcall(ObjectPool.new, function() return {} end, -1))
local empty = ObjectPool.new(function() return {} end, 0)
assert(ObjectPool.take(empty) == nil)
local failed = ObjectPool.new(function() return {} end, 1, function()
    error("prepare failed")
end)
assert(not pcall(ObjectPool.take, failed))
created, leased, available = ObjectPool.stats(failed)
assert(created == 1 and leased == 0 and available == 1)

local played, stopped, callbacks = {}, {}, {}
local next_play_id = 0
local backend = {
    play = function(url, properties, callback)
        next_play_id = next_play_id + 1
        played[next_play_id] = { url = url, properties = properties }
        callbacks[next_play_id] = callback
        return next_play_id
    end,
    stop = function(url, properties)
        stopped[#stopped + 1] = properties.play_id
    end,
}
local voices = AudioVoices.new(backend, 2)
local ok, low_id = AudioVoices.play(voices, "/audio#low", 1, { gain = 0.2 })
assert(ok and low_id == 1)
local _, important_id = AudioVoices.play(voices, "/audio#important", 5)
assert(important_id == 2)
local rejected, reason = AudioVoices.play(voices, "/audio#equal", 1)
assert(not rejected and reason == "priority")
local replaced, high_id, evicted_id = AudioVoices.play(voices, "/audio#high", 3)
assert(replaced and high_id == 3 and evicted_id == low_id)
assert(stopped[1] == low_id)
assert(not AudioVoices.finish(voices, low_id), "stale voice completion must not clear a replacement")
callbacks[low_id](nil, nil, { play_id = low_id })
assert(AudioVoices.active(voices) == 2)
assert(AudioVoices.finish(voices, high_id))
assert(not AudioVoices.finish(voices, high_id))
local active, capacity = AudioVoices.active(voices)
assert(active == 1 and capacity == 2)
local stopped_count, failed_count = AudioVoices.stop_all(voices)
assert(stopped_count == 1 and failed_count == 0)
assert(AudioVoices.active(voices) == 0)
local disabled = AudioVoices.new(backend, 0)
local unavailable, unavailable_reason = AudioVoices.play(disabled, "/audio#x", 1)
assert(not unavailable and unavailable_reason == "capacity")
assert(not pcall(AudioVoices.new, {}, 2))

local walls = { ["3:1"] = true, ["3:2"] = true }
local function can_walk(x, y) return not walls[x .. ":" .. y] end
local reachable, reachable_count, complete =
    GridSearch.flood_fill(5, 3, 1, 1, can_walk)
assert(complete and reachable_count == 13)
assert(reachable[3][3] and not reachable[1][3])
local path, discovered, status =
    GridSearch.shortest_path(5, 3, 1, 1, 5, 1, can_walk)
assert(status == "found" and discovered >= #path and #path == 9)
for i, point in ipairs(path) do
    assert(can_walk(point.x, point.y))
    if i > 1 then
        local prior = path[i - 1]
        assert(math.abs(point.x - prior.x) + math.abs(point.y - prior.y) == 1)
    end
end
local same, _, same_status = GridSearch.shortest_path(5, 3, 2, 1, 2, 1, can_walk)
assert(same_status == "found" and #same == 1)
local blocked, blocked_count, blocked_status =
    GridSearch.shortest_path(5, 3, 3, 1, 5, 1, can_walk)
assert(blocked == nil and blocked_count == 0 and blocked_status == "blocked")
local limited, _, limit_status =
    GridSearch.shortest_path(5, 3, 1, 1, 5, 1, can_walk, 1)
assert(limited == nil and limit_status == "limit")
local partial, _, flood_complete = GridSearch.flood_fill(5, 3, 1, 1, can_walk, 1)
assert(not flood_complete and partial[1][1])
local isolated_walls = { ["2:1"] = true, ["2:2"] = true, ["2:3"] = true }
local no_path, _, unreachable = GridSearch.shortest_path(5, 3, 1, 1, 5, 1,
    function(x, y) return not isolated_walls[x .. ":" .. y] end)
assert(no_path == nil and unreachable == "unreachable")
assert(not pcall(GridSearch.flood_fill, 0, 3, 1, 1, can_walk))
assert(not pcall(GridSearch.shortest_path, 5, 3, 1, 1, 6, 1, can_walk))
local nearest_x, nearest_y, nearest_radius =
    GridSearch.nearest_walkable(5, 3, 3, 1, can_walk, 1)
assert(nearest_x == 4 and nearest_y == 1 and nearest_radius == 1)
nearest_x, nearest_y, nearest_radius =
    GridSearch.nearest_walkable(5, 3, 1, 1, can_walk, 0)
assert(nearest_x == 1 and nearest_y == 1 and nearest_radius == 0)
local absent_x, absent_y = GridSearch.nearest_walkable(5, 3, 2, 2,
    function() return false end, 2)
assert(absent_x == nil and absent_y == nil)
assert(not pcall(GridSearch.nearest_walkable, 5, 3, 1, 1, can_walk, 6))

local nx, ny, magnitude = Vector2.normalize(3, 4)
near(nx, 0.6); near(ny, 0.8); near(magnitude, 5)
nx, ny, magnitude = Vector2.normalize(0, 0)
near(nx, 0); near(ny, 0); near(magnitude, 0)
nx, ny, magnitude = Vector2.clamp_length(3, 4, 2)
near(nx, 1.2); near(ny, 1.6); near(magnitude, 5)
nx, ny, magnitude = Vector2.clamp_length(1, 0, 3)
near(nx, 1); near(ny, 0); near(magnitude, 1)
local mx, my, remaining, reached = Vector2.move_towards(0, 0, 10, 0, 3)
near(mx, 3); near(my, 0); near(remaining, 7); assert(not reached)
mx, my, remaining, reached = Vector2.move_towards(2, 4, 3, 4, 5)
near(mx, 3); near(my, 4); near(remaining, 0); assert(reached)
mx, my, remaining, reached = Vector2.move_towards(1, 2, 1, 2, 0)
near(mx, 1); near(my, 2); near(remaining, 0); assert(reached)
mx, my = Vector2.rotate(1, 0, math.pi / 2)
near(mx, 0); near(my, 1)
assert(not pcall(Vector2.clamp_length, 1, 2, -1))
assert(not pcall(Vector2.normalize, 0/0, 1))

local disk = {}
local function clone(value)
    if type(value) ~= "table" then return value end
    local copy = {}
    for key, item in pairs(value) do copy[key] = clone(item) end
    return copy
end
local backend = {
    load = function(path) return clone(disk[path]) end,
    save = function(path, record) disk[path] = clone(record); return true end,
}
local function valid_profile(profile)
    return type(profile) == "table" and type(profile.coins) == "number" and profile.coins >= 0
end
local store = SaveSlots.new(backend, { "profile.a", "profile.b" }, { validate = valid_profile })
local empty_payload, empty_revision, empty_slot = store:load()
assert(empty_payload == nil and empty_revision == 0 and empty_slot == nil)
local ok, revision, slot = store:save({ coins = 10, items = { "wand" }, flags = { boss = true } })
assert(ok and revision == 1 and slot == 1)
ok, revision, slot = store:save({ coins = 25, items = { "wand", "orb" }, flags = { boss = true } })
assert(ok and revision == 2 and slot == 2)
local restored = SaveSlots.new(backend, { "profile.a", "profile.b" }, { validate = valid_profile })
local payload, loaded_revision, loaded_slot = restored:load()
assert(loaded_revision == 2 and loaded_slot == 2 and payload.coins == 25 and #payload.items == 2)
local rejected, reason = restored:save({ coins = -1 })
assert(not rejected and reason == "invalid_payload")
assert(restored:save({ coins = 30 }))
local tie_disk = {
    ["profile.a"] = { format = 1, revision = 8, payload = { coins = 8 } },
    ["profile.b"] = { format = 1, revision = 8, payload = { coins = 9 } },
}
local tie_backend = {
    load = function(path) return clone(tie_disk[path]) end,
    save = function() return true end,
}
local _, _, tie_slot = SaveSlots.new(tie_backend, { "profile.a", "profile.b" }):load()
assert(tie_slot == 1, "equal revisions should prefer the first slot")

local corrupt_disk = clone(disk)
local corrupt_backend = {
    load = function(path) return clone(corrupt_disk[path]) end,
    save = function(path, record)
        corrupt_disk[path] = clone(record)
        corrupt_disk[path].payload.coins = "corrupt"
        return true
    end,
}
local guarded = SaveSlots.new(corrupt_backend, { "profile.a", "profile.b" }, { validate = valid_profile })
local _, prior_revision, prior_slot = guarded:load()
local saved, verify_reason = guarded:save({ coins = 999 })
assert(not saved and verify_reason == "verify_failed")
local _, committed_revision, committed_slot = guarded:committed()
assert(committed_revision == prior_revision and committed_slot == prior_slot)
local recovery = SaveSlots.new(backend, { "profile.a", "profile.b" }, { validate = valid_profile })
local recovered, recovery_revision, recovery_slot = recovery:load()
assert(recovered.coins == 30 and recovery_revision == 3 and recovery_slot == 1)
local fallback, fallback_revision, fallback_slot =
    SaveSlots.new(corrupt_backend, { "profile.a", "profile.b" }, { validate = valid_profile }):load()
assert(fallback.coins == 30 and fallback_revision == 3 and fallback_slot == 1)
assert(not pcall(SaveSlots.new, {}, { "a", "b" }))
assert(not pcall(SaveSlots.new, backend, { "same", "same" }))

local fixed = FixedStep.new(0.1, 0.5, 3)
local ticks = {}
local steps, alpha, dropped = FixedStep.advance(fixed, 0.35, function(step, tick)
    assert(math.abs(step - 0.1) < 1e-10)
    ticks[#ticks + 1] = tick
end)
assert(steps == 3 and math.abs(alpha - 0.5) < 1e-8 and dropped == 0)
steps, alpha, dropped = FixedStep.advance(fixed, 0.5, function(_, tick)
    ticks[#ticks + 1] = tick
end)
assert(steps == 3 and math.abs(alpha - 0.5) < 1e-8)
assert(math.abs(dropped - 0.2) < 1e-8)
steps, alpha, dropped = FixedStep.advance(fixed, 1.2, function(_, tick)
    ticks[#ticks + 1] = tick
end)
assert(steps == 3 and math.abs(alpha - 0.5) < 1e-8)
assert(math.abs(dropped - 0.9) < 1e-8)
assert(#ticks == 9 and ticks[1] == 1 and ticks[9] == 9)
assert(not pcall(FixedStep.advance, fixed, -0.1, function() end))
assert(not pcall(FixedStep.new, 0, 0.1, 4))
assert(not pcall(FixedStep.new, 0.1, 0.05, 4))
assert(not pcall(FixedStep.new, 0.1, 0.5, 1025))

local tiny = FixedStep.new(1e-15, 1e-12, 4)
local tiny_steps = FixedStep.advance(tiny, 0, function() end)
assert(tiny_steps == 0)

print("Visual Core runtime modules passed")
