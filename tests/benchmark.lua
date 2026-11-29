local geometry = require "visual_core.geometry"
local particles = require "visual_core.particles"
local quality = require "visual_core.quality"

local frames, dt = 12000, 1 / 60
for _, name in ipairs({ "low", "medium", "high" }) do
    local limits = quality.profile(name)
    local state, vertices = particles.new(42, limits.particles), {}
    local start = os.clock()
    for i = 1, frames do
        if state.count == 0 then particles.burst(state, limits.particles, 0, 0, 60, 1.5) end
        particles.update(state, dt)
        geometry.ring(vertices, limits.segments, 126, 0.3, i * dt)
    end
    local ms = (os.clock() - start) * 1000 / frames
    print(string.format("%-6s %2d particles / %2d segments / %.4f ms CPU per simulated frame",
        name, limits.particles, limits.segments, ms))
    assert(ms < 2, "CPU regression in profile " .. name)
end
