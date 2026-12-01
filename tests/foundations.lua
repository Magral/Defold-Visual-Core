local Random = require "visual_core.random"
local Noise = require "visual_core.noise"
local Color = require "visual_core.color"
local Raster = require "visual_core.raster"
local DynamicTexture = require "visual_core.dynamic_texture"

local function near(actual, expected, tolerance)
    assert(math.abs(actual - expected) <= (tolerance or 1e-8),
        tostring(actual) .. " ~= " .. tostring(expected))
end

local first, second = Random.new(42), Random.new(42)
for _ = 1, 20 do
    assert(first:next_integer() == second:next_integer(), "random streams diverged")
end
local parent_a, parent_b = Random.new(7), Random.new(7)
local child_a, child_b = parent_a:fork("planet"), parent_b:fork("planet")
assert(child_a:next_integer() == child_b:next_integer())
assert(parent_a:next_integer() == parent_b:next_integer(), "fork consumed the parent stream")
assert(Random.hash(42, "biome") == Random.hash(42, "biome"))
assert(Random.hash(42, "biome") ~= Random.hash(42, "species"))
local clone_source = Random.new(9)
clone_source:next_integer()
local clone = clone_source:clone()
assert(clone:next_integer() == clone_source:next_integer())
local shuffled_a = Random.new(5):shuffle({ 1, 2, 3, 4, 5 })
local shuffled_b = Random.new(5):shuffle({ 1, 2, 3, 4, 5 })
for index = 1, #shuffled_a do assert(shuffled_a[index] == shuffled_b[index]) end
assert(Random.new(2):integer(-3, 3) >= -3)
assert(Random.new(2):integer(-3, 3) <= 3)
assert(not pcall(Random.new(1).integer, Random.new(1), 2, 1))

local value = Noise.value(3.25, 7.75, 42)
near(value, Noise.value(3.25, 7.75, 42))
assert(value >= 0 and value <= 1)
near(Noise.value(0.25, 0.75, 42, 4, 5),
    Noise.value(4.25, 5.75, 42, 4, 5))
local fractal = Noise.fbm(0.25, 0.75, 42, {
    octaves = 4, frequency = 1, lacunarity = 2, persistence = 0.5,
    period_x = 4, period_y = 5,
})
assert(fractal >= 0 and fractal <= 1)
near(fractal, Noise.fbm(4.25, 5.75, 42, {
    octaves = 4, frequency = 1, lacunarity = 2, persistence = 0.5,
    period_x = 4, period_y = 5,
}))
local ridge = Noise.ridged(1.2, 3.4, 42)
local cell = Noise.cellular(1.2, 3.4, 42)
assert(ridge >= 0 and ridge <= 1 and cell >= 0 and cell <= 1)
local wx, wy = Noise.warp(2, 3, 42, 0.5, 1)
assert(wx ~= 2 or wy ~= 3)
assert(not pcall(Noise.fbm, 1, 2, 3, { octaves = 9 }))

local red = Color.from_hex("#FF0000")
local blue = Color.from_hex("#0000FF80")
local purple = Color.mix(red, blue, 0.5)
near(purple.r, 0.5)
near(purple.b, 0.5)
near(blue.a, 128 / 255)
assert(Color.to_hex(red) == "#FF0000")
assert(Color.to_hex(blue, true) == "#0000FF80")
local premultiplied = Color.premultiply(Color.new(1, 0.5, 0.25, 0.5))
near(premultiplied.r, 0.5)
near(premultiplied.g, 0.25)
near(Color.unpremultiply(premultiplied).g, 0.5)
near(Color.luminance(Color.new(1, 1, 1)), 1)
assert(not pcall(Color.mix, { r = 2, g = 0, b = 0 }, red, 0.5))
local gradient = Color.gradient({
    { at = 0, color = Color.new(0, 0, 0) },
    { at = 1, color = Color.new(1, 1, 1) },
}, 0.25)
near(gradient.r, 0.25)

local fit_scale, fit_y, fit_x_offset, fit_y_offset, fit_width, fit_height =
    require("visual_core.screen_layout").fit(100, 100, 200, 100, "contain")
near(fit_scale, 1)
near(fit_y, 1)
near(fit_x_offset, 50)
near(fit_y_offset, 0)
near(fit_width, 100)
near(fit_height, 100)
local stretched_x, stretched_y = require("visual_core.screen_layout").fit(100, 100, 200, 100, "stretch")
near(stretched_x, 2)
near(stretched_y, 1)
assert(not pcall(require("visual_core.screen_layout").fit, 0, 100, 200, 100))
assert(not pcall(require("visual_core.screen_layout").fit, math.huge, 100, 200, 100))

near(require("visual_core.animation").smoothstep(0, 1, 0.5), 0.5)
near(require("visual_core.animation").damp(0, 10, 2, 0), 0)
near(require("visual_core.animation").damp(0, 10, 2, 100), 10, 1e-8)

local straight = string.char(200, 100, 50, 128)
local premultiplied_bytes = Raster.premultiply(straight, 1, 1)
local pr, pg, pb, pa = premultiplied_bytes:byte(1, 4)
assert(pr == 100 and pg == 50 and pb == 25 and pa == 128)
local restored = Raster.unpremultiply(premultiplied_bytes, 1, 1)
local rr, rg, rb, ra = restored:byte(1, 4)
assert(math.abs(rr - 200) <= 1 and math.abs(rg - 100) <= 1
    and math.abs(rb - 50) <= 1 and ra == 128)

local background = string.char(0, 0, 0, 255)
local foreground = string.char(128, 0, 0, 128)
local composite = Raster.composite(background, 1, 1, foreground, 1, 1)
local cr, cg, cb, ca = composite:byte(1, 4)
assert(cr == 128 and cg == 0 and cb == 0 and ca == 255)
local scaled = Raster.resize_nearest(string.char(255, 0, 0, 255, 0, 255, 0, 255),
    2, 1, 4, 1)
assert(#scaled == 16)
assert(scaled:sub(1, 4) == scaled:sub(5, 8))
assert(scaled:sub(9, 12) == scaled:sub(13, 16))
local cropped, crop_width, crop_height = Raster.crop(scaled, 4, 1, 1, 0, 2, 1)
assert(#cropped == 8 and crop_width == 2 and crop_height == 1)
local left, top, width, height = Raster.alpha_bounds(
    string.char(0, 0, 0, 0, 0, 0, 0, 255, 0, 0, 0, 0, 0, 0, 0, 255),
    4, 1)
assert(left == 1 and top == 0 and width == 3 and height == 1)

local previous_gui = gui
local calls = {}
gui = {
    new_texture = function(name, width, height, format, pixels, flip_vertically)
        calls[#calls + 1] = { "new", name, width, height, format, pixels, flip_vertically }
        return true
    end,
    set_texture_data = function(name, width, height, format, pixels, flip_vertically)
        calls[#calls + 1] = { "update", name, width, height, format, pixels, flip_vertically }
        return true
    end,
}
local texture = DynamicTexture.new("test_texture", 1, 1)
assert(DynamicTexture.upload(texture, background, "revision-1"))
assert(DynamicTexture.is_ready(texture) and #calls == 1 and calls[1][1] == "new")
assert(calls[1][7] == true)
assert(not DynamicTexture.upload(texture, background, "revision-1") and #calls == 1)
assert(DynamicTexture.upload(texture, foreground, "revision-2"))
assert(#calls == 2 and calls[2][1] == "update")
DynamicTexture.invalidate(texture)
assert(DynamicTexture.is_ready(texture))
assert(DynamicTexture.upload(texture, background, "revision-1"))
assert(#calls == 3 and calls[3][1] == "update")
assert(not pcall(DynamicTexture.new, "bad", 0, 1))
local unflipped = DynamicTexture.new("unflipped", 1, 1, { flip_vertically = false })
assert(DynamicTexture.upload(unflipped, background, "revision-1"))
assert(calls[4][1] == "new" and calls[4][7] == false)
gui = previous_gui

print("Visual Core universal foundation tests passed")
