local palette_map = require "visual_core.palette_map"

local source = {
    { r = 12, g = 24, b = 36 },
    { r = 80, g = 96, b = 112 },
}
local target = {
    { r = 220, g = 96, b = 44 },
    { r = 72, g = 184, b = 232 },
}
local rgba = table.concat({
    string.char(12, 24, 36, 255),
    string.char(80, 96, 112, 128),
    string.char(1, 2, 3, 255),
    string.char(12, 24, 36, 0),
})
local result, changed = palette_map.remap(rgba, 2, 2, source, target)
assert(#result == #rgba and changed == 2)

local function pixel(index)
    return result:byte((index - 1) * 4 + 1, index * 4)
end
local r, g, b, a = pixel(1)
assert(r == 220 and g == 96 and b == 44 and a == 255)
r, g, b, a = pixel(2)
assert(r == 72 and g == 184 and b == 232 and a == 128,
    "semi-transparent pixels must retain their original alpha")
r, g, b, a = pixel(3)
assert(r == 1 and g == 2 and b == 3 and a == 255,
    "colors outside the source palette must remain unchanged")
r, g, b, a = pixel(4)
assert(r == 12 and g == 24 and b == 36 and a == 0,
    "fully transparent pixels must remain unchanged")

local repeated, repeated_count = palette_map.remap(rgba, 2, 2, source, target)
assert(repeated == result and repeated_count == changed,
    "palette remapping must be deterministic")
local identity, identity_count = palette_map.remap(rgba, 2, 2, source, source)
assert(identity == rgba and identity_count == 0, "identity mapping must preserve the image")

assert(not pcall(palette_map.remap, rgba, 1, 2, source, target),
    "invalid image dimensions must be rejected")
assert(not pcall(palette_map.remap, "short", 2, 2, source, target),
    "invalid RGBA byte count must be rejected")
assert(not pcall(palette_map.remap, rgba, 2, 2, source, {}),
    "palette length mismatch must be rejected")
assert(not pcall(palette_map.remap, rgba, 2, 2,
    { source[1], source[1] }, target),
    "duplicate source colors must be rejected")
assert(not pcall(palette_map.remap, rgba, 2, 2,
    { { r = 256, g = 0, b = 0 }, source[2] }, target),
    "out-of-range palette channels must be rejected")
assert(not pcall(palette_map.remap, rgba, 2, 2,
    { source[1] }, target),
    "palette size mismatch must be rejected")

print("Palette map functional tests passed")
