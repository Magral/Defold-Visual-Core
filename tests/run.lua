local animation = require "visual_core.animation"
local geometry = require "visual_core.geometry"
local particles = require "visual_core.particles"
local quality = require "visual_core.quality"
local raster = require "demo.raster"
local nature = require "visual_core.procedural_nature"
local light_mask = require "visual_core.light_mask"
local weather = require "visual_core.weather"
local atmosphere = require "visual_core.atmosphere_texture"
local vegetation = require "visual_core.vegetation_motion"
local vegetation_field = require "visual_core.vegetation_field"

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
assert(quality.profile("high",{aurora=false}).aurora==false)
assert(quality.profile("low").surface_material)
assert(quality.profile("medium").light_rays)
assert(not quality.profile("high", { surface_material = false }).surface_material)
assert(not pcall(quality.profile, "unknown"))


for _, mode in ipairs({ "flora", "crystal", "light_mask", "shadow", "decals", "texture_atlas", "clouds", "vegetation", "aquatic", "vegetation_field", "volume_form", "volume_normal", "volume_sphere" }) do
    local pixels, w, h = raster.render(mode, 42, 0.65)
    assert(w > 0 and h > 0 and #pixels == w * h * 4, mode)
    assert(pixels == raster.render(mode, 42, 0.65), mode .. " is not deterministic")
end

local rain=weather.new(9,"rain",16,600,428)
weather.update(rain,0.1,40)
assert(rain.count==16)
local sky,sw,sh=atmosphere.generate(80,48,9,"storm")
assert(#sky==sw*sh*4)
local sway,tilt=vegetation.sway(1.5,0.7,0.8,0.2)
assert(type(sway)=="number" and type(tilt)=="number")
local chain,angles=vegetation.chain(2.1,0.8,0.7,8,0.4,1.1)
assert(#chain==8 and #angles==8)
local field,field_count=vegetation_field.generate(42,128,96,{count=12,min_distance=8})
assert(#field==12 and field_count==12)

print("Visual Core Lua tests passed")

require "tests.shared_runtime"
require "tests.procedural_audio"
require "tests.geometry"
require "tests.scene_chunks"
require "tests.planetary_visual_pipeline"

require "tests.mobile_input"

require "tests.work_queue"
