local animation = require "visual_core.animation"
local geometry = require "visual_core.geometry"
local particles = require "visual_core.particles"
local quality = require "visual_core.quality"
local stats = require "visual_core.frame_stats"
local raster = require "demo.raster"

local function near(actual, expected)
    assert(math.abs(actual - expected) < 1e-8, tostring(actual) .. " vs " .. tostring(expected))
end

near(animation.pulse(0, 4), 0)
near(animation.pulse(2, 4), 1)
near(animation.pulse(14, 4), 1)
near(animation.pulse(0, 4, 0.5), 1)
assert(not pcall(animation.pulse, 0, 0))

local vertices = {}
assert(geometry.ring(vertices, 48, 12, 0, 0) == vertices and #vertices == 96)
for i = 1, #vertices, 2 do
    near(vertices[i] ^ 2 + vertices[i + 1] ^ 2, 144)
end
geometry.ring(vertices, 16, 12, 0.2, 0.8)
assert(#vertices == 32)
assert(not pcall(geometry.ring, vertices, 129, 12, 0, 0))

local a, b = particles.new(7, 4), particles.new(7, 4)
assert(particles.burst(a, 3, 4, 5, 10, 0.5) == 3)
particles.burst(b, 3, 4, 5, 10, 0.5)
for i = 1, a.count do
    near(a.particles[i].vx, b.particles[i].vx)
    near(a.particles[i].vy, b.particles[i].vy)
end
assert(particles.burst(a, 10, 4, 5, 10, 1) == 1)
particles.update(a, 0.5)
assert(a.count == 1)
near(a.particles[1].x, 4 + a.particles[1].vx * 0.5)
particles.update(a, 0.5)
assert(a.count == 0)
assert(particles.burst(a, 4, 0, 0, 1, 1) == 4)
assert(particles.burst(particles.new(7, 0), 1, 0, 0, 1, 1) == 0)

local limits = quality.profile("high", { noise = false, particles = false, vignette = false })
assert(not limits.noise and not limits.vignette and limits.particles == 0 and limits.water)
assert(quality.profile("high").particles == 64 and quality.profile("high").vignette)
assert(not quality.profile("low").vignette and quality.profile("low", { vignette = true }).vignette)
assert(not pcall(quality.profile, "unknown"))

local frames = stats.new(3)
assert(stats.report(frames) == nil)
for _, dt in ipairs({ 0.2, 0.01, 0.01, 0.025 }) do stats.push(frames, dt) end
local fps, p95, missed = stats.report(frames)
near(fps, 3 / 0.045)
near(p95, 25)
assert(missed == 1)

for _, mode in ipairs({ "planet", "space", "landscape", "palette", "portrait", "settlement" }) do
    local pixels, w, h = raster.render(mode, 42, 0.65)
    assert(w > 0 and h > 0 and #pixels == w * h * 4, mode)
    assert(pixels == raster.render(mode, 42, 0.65), mode .. " is not deterministic")
end

print("Visual Core Lua tests passed")
