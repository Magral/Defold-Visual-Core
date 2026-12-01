local iso = require "visual_core.isometric"

local function near(a, b)
    return math.abs(a - b) < 1e-9
end

local points = {
    { 0, 0, 0 },
    { 3, 5, 7 },
    { -2, 4, -3 },
    { 2.5, -1.25, 12.5 },
}
for _, point in ipairs(points) do
    local x, y = iso.project(point[1], point[2], 64, 32, 120, 240, point[3])
    local tile_x, tile_y = iso.unproject(x, y, 64, 32, 120, 240, point[3])
    assert(near(tile_x, point[1]) and near(tile_y, point[2]),
        "isometric projection must round-trip tile coordinates")
end

local x, y = iso.project(3, 5, 64, 32, 100, 200, 7)
assert(near(x, 36) and near(y, 79), "projection must include origin and elevation")

-- Arcane Genome and Shattered Realms use screen/GUI coordinates with Y increasing down.
for _, point in ipairs(points) do
    local down_x, down_y = iso.project_down(point[1], point[2], 64, 32, 120, 240, point[3])
    local tile_x, tile_y = iso.unproject_down(down_x, down_y, 64, 32, 120, 240, point[3])
    assert(near(tile_x, point[1]) and near(tile_y, point[2]),
        "downward-Y projection must round-trip tile coordinates")
end

local down_x, down_y = iso.project_down(3, 5, 64, 32, 100, 200, 7)
assert(near(down_x, 36) and near(down_y, 321),
    "downward-Y projection must preserve origin and upward elevation")
local arcane_x, arcane_y = iso.project_down(3, 5, 64, 32, 480, 320)
assert(near(arcane_x, 416) and near(arcane_y, 448),
    "Arcane Genome tile spacing must match tile*0.5 by tile*0.25")
local shattered_x, shattered_y = iso.project_down(3, 5, 64, 32)
assert(near(shattered_x, -64) and near(shattered_y, 128),
    "Shattered Realms tile spacing must match 64x32 diamonds")
assert(near(iso.depth_key(3, 5), 8))
assert(iso.diamond_contains(x, y, x, y, 64, 32))
assert(iso.diamond_contains(x + 32, y, x, y, 64, 32),
    "diamond edge must be included")
assert(not iso.diamond_contains(x + 33, y, x, y, 64, 32),
    "points beyond the diamond edge must be rejected")
assert(not iso.diamond_contains(x, y + 17, x, y, 64, 32))

local items = {
    { id = "front", tile_x = 3, tile_y = 2, order = 3 },
    { id = "back", tile_x = 0, tile_y = 1 },
    { id = "same-depth-late", tile_x = 4, tile_y = 1, order = 2 },
    { id = "same-depth-early", tile_x = 2, tile_y = 3, order = 1 },
    { id = "same-depth-stable", tile_x = 1, tile_y = 4, order = 1 },
}
local sorted = iso.sort(items)
assert(sorted[1].id == "back")
assert(sorted[2].id == "same-depth-early")
assert(sorted[3].id == "same-depth-stable",
    "items with equal depth and order must retain their original order")
assert(sorted[4].id == "same-depth-late")
assert(sorted[5].id == "front")
assert(items[1].id == "front", "sorting must not mutate the input list")

assert(not pcall(iso.project, 1, 2, 0, 32))
assert(not pcall(iso.project, 1, 2, 64, 32, false, 0, 0))
assert(not pcall(iso.unproject, 1, 2, 64, -1))
assert(not pcall(iso.project_down, 1, 2, 0, 32))
assert(not pcall(iso.unproject_down, 1, 2, 64, 0, 0, false))
assert(not pcall(iso.diamond_contains, 0, 0, 0, 0, 0, 32))
assert(not pcall(iso.sort, { { tile_x = 1 } }))
assert(not pcall(iso.sort, { { tile_x = 1, tile_y = 2, order = 0 / 0 } }))

print("Isometric projection and sorting functional tests passed")
