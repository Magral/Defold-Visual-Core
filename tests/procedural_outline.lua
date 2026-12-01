local outline = require "visual_core.procedural_outline"
local w, h = 16, 12
local pixels = {}
for y = 0, h - 1 do
    for x = 0, w - 1 do
        local inside = (x - 7.5)^2 + (y - 5.5)^2 <= 16
        pixels[#pixels + 1] = string.char(220, 180, 90, inside and 255 or 0)
    end
end
local source = table.concat(pixels)
local a, g, ow, oh = outline.generate(w, h, source, { outline_width = 2, glow_radius = 5 })
assert(ow == w + 10 and oh == h + 10)
assert(#a == ow * oh * 4 and #g == #a)
assert(a == select(1, outline.generate(w, h, source, { outline_width = 2, glow_radius = 5 })))
assert(g == select(2, outline.generate(w, h, source, { outline_width = 2, glow_radius = 5 })))
local function alpha(image, x, y)
    return image:byte((y * ow + x) * 4 + 4)
end
assert(alpha(a, 13, 11) == 0)
assert(alpha(a, 18, 11) > 0)
assert(alpha(g, 21, 11) > 0)
assert(alpha(g, 0, 0) == 0)
local transparent = string.rep(string.char(0, 0, 0, 0), w * h)
local empty_outline, empty_glow = outline.generate(w, h, transparent)
assert(empty_outline == string.rep(string.char(0, 0, 0, 0), (w + 36) * (h + 36)))
assert(empty_glow == empty_outline)
assert(not pcall(outline.generate, 0, h, source))
assert(not pcall(outline.generate, w, h, "short"))
assert(not pcall(outline.generate, w, h, source, { padding = 2, glow_radius = 5 }))
assert(not pcall(outline.generate, w, h, source, { padding = 1, outline_width = 4, glow_radius = 1 }))
local _, _, fractional_width = outline.generate(w, h, source, { outline_width = 3.5, glow_radius = 1 })
assert(fractional_width == w + 8)
print("Procedural outline functional tests passed")
