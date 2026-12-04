local M = {}
local MAX_STEPS = 1024

local function finite(value)
    return type(value) == "number" and value == value
        and value > -math.huge and value < math.huge
end

function M.new(step_seconds, max_frame_seconds, max_steps)
    step_seconds = step_seconds or 1 / 30
    max_frame_seconds = max_frame_seconds or 0.15
    max_steps = max_steps or 4
    assert(finite(step_seconds) and step_seconds > 0,
        "step_seconds must be finite and positive")
    assert(finite(max_frame_seconds) and max_frame_seconds >= step_seconds,
        "max_frame_seconds must be at least one step")
    assert(finite(max_steps) and max_steps >= 1 and max_steps <= MAX_STEPS
        and max_steps % 1 == 0, "max_steps must be an integer from 1 to 1024")
    return {
        step_seconds = step_seconds,
        max_frame_seconds = max_frame_seconds,
        max_steps = max_steps,
        accumulator = 0,
        tick = 0,
    }
end

function M.advance(state, dt, callback)
    assert(type(state) == "table" and finite(state.step_seconds)
        and finite(state.max_frame_seconds) and finite(state.accumulator)
        and finite(state.tick), "invalid fixed-step clock")
    assert(finite(dt) and dt >= 0, "dt must be finite and non-negative")
    assert(type(callback) == "function", "callback must be a function")

    local accepted = math.min(dt, state.max_frame_seconds)
    local dropped = dt - accepted
    state.accumulator = state.accumulator + accepted
    local steps = 0
    local epsilon = state.step_seconds * 1e-12

    while steps < state.max_steps and state.accumulator + epsilon >= state.step_seconds do
        state.accumulator = state.accumulator - state.step_seconds
        if state.accumulator < 0 and state.accumulator > -epsilon then
            state.accumulator = 0
        end
        state.tick = state.tick + 1
        steps = steps + 1
        callback(state.step_seconds, state.tick)
    end

    if steps == state.max_steps and state.accumulator + epsilon >= state.step_seconds then
        local remainder = state.accumulator % state.step_seconds
        dropped = dropped + state.accumulator - remainder
        state.accumulator = remainder
    end

    return steps, state.accumulator / state.step_seconds, dropped
end

return M
