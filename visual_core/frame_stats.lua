local M = {}

function M.new(capacity)
    assert(capacity >= 1 and capacity % 1 == 0, "expected a positive sample count")
    return { samples = {}, sorted = {}, count = 0, cursor = 1, capacity = capacity }
end

function M.push(state, dt)
    if dt <= 0 then
        return
    end
    state.samples[state.cursor] = dt
    state.cursor = state.cursor % state.capacity + 1
    state.count = math.min(state.count + 1, state.capacity)
end

function M.report(state)
    if state.count == 0 then
        return nil
    end
    local sum, missed = 0, 0
    for i = 1, state.count do
        local dt = state.samples[i]
        state.sorted[i] = dt
        sum = sum + dt
        if dt > 1 / 60 + 0.0005 then
            missed = missed + 1
        end
    end
    table.sort(state.sorted)
    return state.count / sum, state.sorted[math.ceil(state.count * 0.95)] * 1000, missed
end

return M
