local M = {}
local MODULUS = 2147483647

function M.new(seed, capacity)
    assert(capacity >= 0 and capacity <= 256 and capacity % 1 == 0, "expected 0–256 particles")
    local state = { particles = {}, count = 0, capacity = capacity, seed = math.floor(seed) % (MODULUS - 1) + 1 }
    for i = 1, capacity do
        state.particles[i] = {}
    end
    return state
end

local function random(state)
    state.seed = state.seed * 16807 % MODULUS
    return state.seed / MODULUS
end

function M.burst(state, count, x, y, speed, lifetime)
    assert(count >= 0 and count % 1 == 0 and speed >= 0 and lifetime > 0, "invalid particle burst")
    local added = math.min(count, state.capacity - state.count)
    for i = state.count + 1, state.count + added do
        local particle = state.particles[i]
        local angle = random(state) * math.pi * 2
        local velocity = speed * (0.35 + random(state) * 0.65)
        particle.x, particle.y = x, y
        particle.vx, particle.vy = math.cos(angle) * velocity, math.sin(angle) * velocity
        particle.age, particle.life = 0, lifetime
    end
    state.count = state.count + added
    return added
end

function M.update(state, dt)
    assert(dt >= 0, "invalid particle time step")
    local particles = state.particles
    local i = 1
    while i <= state.count do
        local p = particles[i]
        p.age = p.age + dt
        if p.age >= p.life then
            particles[i], particles[state.count] = particles[state.count], p
            state.count = state.count - 1
        else
            p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
            i = i + 1
        end
    end
end

return M
