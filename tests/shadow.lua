local shadow = require "visual_core.shadow"

local function alpha_at(rgba, width, x, y)
    return rgba:byte((y * width + x) * 4 + 4)
end

local function centroid_x(rgba, width, height)
    local weighted, total = 0, 0
    for y = 0, height - 1 do
        for x = 0, width - 1 do
            local alpha = alpha_at(rgba, width, x, y)
            weighted = weighted + (x + 0.5) * alpha
            total = total + alpha
        end
    end
    assert(total > 0, "shadow mask must contain visible pixels")
    return weighted / total
end

local function visible_pixels(rgba)
    local count = 0
    for offset = 4, #rgba, 4 do
        if rgba:byte(offset) > 0 then count = count + 1 end
    end
    return count
end

local width, height = 64, 48
local contact = shadow.generate(width, height, {
    center_x = 0.5, center_y = 0.5, radius_x = 0.28, radius_y = 0.13,
    height = 0, opacity = 0.62,
})
assert(#contact == width * height * 4)
assert(contact == shadow.generate(width, height, {
    center_x = 0.5, center_y = 0.5, radius_x = 0.28, radius_y = 0.13,
    height = 0, opacity = 0.62,
}), "shadow generation must be deterministic")
assert(alpha_at(contact, width, 31, 23) > alpha_at(contact, width, 0, 0),
    "contact shadow must be strongest near its center")
assert(alpha_at(contact, width, 0, 0) == 0, "outside the ellipse must be transparent")

local cast = shadow.generate(width, height, {
    center_x = 0.5, center_y = 0.5, radius_x = 0.28, radius_y = 0.13,
    height = 0.8, light_angle = 0, offset_scale = 0.22, spread = 0.55,
})
assert(centroid_x(cast, width, height) < centroid_x(contact, width, height),
    "light from the left-to-right direction must project the shadow left")
assert(visible_pixels(cast) > visible_pixels(contact),
    "height must spread the projected shadow")

for _, rgba in ipairs({ contact, cast }) do
    for offset = 1, #rgba, 4 do
        local red, green, blue, alpha = rgba:byte(offset, offset + 3)
        assert(red <= alpha and green <= alpha and blue <= alpha,
            "shadow mask must use premultiplied alpha")
    end
end

local transparent = shadow.generate(16, 16, { opacity = 0 })
assert(visible_pixels(transparent) == 0, "zero opacity must be transparent")
assert(not pcall(shadow.generate, 1, 16), "invalid dimensions must be rejected")
assert(not pcall(shadow.generate, 16, 16, { radius_x = 0 }))
assert(not pcall(shadow.generate, 16, 16, { height = 1.1 }))
assert(not pcall(shadow.generate, 16, 16, { light_angle = 0 / 0 }))
assert(not pcall(shadow.generate, 16, 16, { color = { r = 1.1, g = 0, b = 0 } }))

print("Soft shadow functional tests passed")
