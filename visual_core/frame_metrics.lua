-- Ограниченная статистика времени кадра. Не меняет FPS и качество.
local M = {}
function M.new(capacity)
    capacity = capacity or 240
    assert(type(capacity) == "number" and capacity >= 1 and capacity <= 4096
        and capacity == math.floor(capacity), "invalid capacity")
    return {capacity=capacity, samples={}, count=0, next_index=1}
end
-- dt в секундах, как в update Defold. Невалидные измерения не записываются.
function M.push(state, dt)
    if type(dt) ~= "number" or not (dt > 0 and dt <= 3600) then return false end
    state.samples[state.next_index] = dt * 1000
    state.next_index = state.next_index % state.capacity + 1
    state.count = math.min(state.capacity, state.count + 1)
    return true
end
function M.clear(state)
    state.samples, state.count, state.next_index = {}, 0, 1
end
-- Снимок вызывается редко (например, раз в секунду), а не каждый кадр.
-- Бюджет в миллисекундах; превышение считается строго выше бюджета.
function M.snapshot(state, budget_ms)
    budget_ms = budget_ms or 1000/60
    assert(type(budget_ms) == "number" and budget_ms > 0 and budget_ms <= 3600000, "invalid budget")
    local n = state.count
    if n == 0 then return {count=0,mean_ms=0,fps=0,p50_ms=0,p95_ms=0,p99_ms=0,max_ms=0,over_budget=0} end
    local sorted, sum, over = {}, 0, 0
    for i=1,n do
        local v = state.samples[i]
        sorted[i] = v
        sum = sum + v
        if v > budget_ms then over = over+1 end
    end
    table.sort(sorted)
    local mean = sum/n
    return {count=n, mean_ms=mean, fps=1000/mean,
        p50_ms=sorted[math.ceil(n*0.50)], p95_ms=sorted[math.ceil(n*0.95)],
        p99_ms=sorted[math.ceil(n*0.99)], max_ms=sorted[n], over_budget=over}
end
return M
