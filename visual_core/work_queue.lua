local M = {}

local function integer(value, minimum)
    return type(value) == "number" and value == value and value < math.huge
        and value % 1 == 0 and value >= minimum
end

function M.new(capacity)
    assert(integer(capacity, 1), "capacity must be a positive integer")
    return {
        capacity = capacity,
        items = {},
        head = 1,
        tail = 0,
        count = 0,
        next_id = 1,
        current = nil,
        running = false,
    }
end

local function compact(state, force)
    if not force and state.head <= state.capacity then return end
    local items, tail = {}, 0
    for index = state.head, state.tail do
        local item = state.items[index]
        if item then
            tail = tail + 1
            items[tail] = item
        end
    end
    state.items = items
    state.head = 1
    state.tail = tail
end

function M.enqueue(state, callback)
    assert(type(state) == "table" and type(state.capacity) == "number",
        "invalid work queue")
    assert(type(callback) == "function", "work item must be a function")
    if state.count >= state.capacity then return false end
    local id = state.next_id
    state.next_id = id + 1
    state.tail = state.tail + 1
    state.items[state.tail] = { id = id, callback = callback }
    state.count = state.count + 1
    return id
end

function M.cancel(state, id)
    for index = state.head, state.tail do
        local item = state.items[index]
        if item and item.id == id then
            state.items[index] = false
            state.count = state.count - 1
            compact(state, true)
            return true
        end
    end
    return false
end

local function pop(state)
    while state.head <= state.tail do
        local item = state.items[state.head]
        state.items[state.head] = nil
        state.head = state.head + 1
        if item then
            state.current = item
            return item
        end
    end
    state.head, state.tail = 1, 0
    return nil
end

-- Run fair slices of FIFO jobs. A callback receives the remaining unit budget
-- and id, then returns done:boolean, consumed_units:integer.
function M.run(state, budget, max_jobs)
    assert(type(state) == "table" and type(state.capacity) == "number",
        "invalid work queue")
    assert(integer(budget, 0), "budget must be a non-negative integer")
    assert(not state.running, "work queue cannot run recursively")
    state.running = true
    max_jobs = max_jobs or state.capacity
    assert(integer(max_jobs, 1), "max_jobs must be a positive integer")

    local used, completed, processed = 0, 0, 0
    while used < budget and processed < max_jobs do
        local item = pop(state)
        if not item then break end
        local available = budget - used
        local ok, done, consumed = pcall(item.callback, available, item.id)
        if not ok then
            state.current = nil
            state.count = state.count - 1
            state.running = false
            compact(state)
            error(done, 0)
        end
        local valid_result = type(done) == "boolean"
            and integer(consumed, 0) and consumed <= available
            and (done or consumed > 0)
        if not valid_result then
            state.current = nil
            state.count = state.count - 1
            state.running = false
            compact(state)
            error("work callback must return done and a valid consumed-unit count", 0)
        end
        used = used + consumed
        processed = processed + 1
        state.current = nil
        if done then
            state.count = state.count - 1
            completed = completed + 1
        else
            state.tail = state.tail + 1
            state.items[state.tail] = item
        end
        compact(state)
    end
    state.running = false
    return used, completed, state.count
end

function M.pending(state)
    return state.count
end

return M
