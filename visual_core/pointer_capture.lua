local M = {}

local function valid_id(id)
    return (type(id) == "number" and id == id and math.abs(id) < math.huge)
        or type(id) == "string"
end

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

function M.new(maximum)
    if maximum ~= nil then
        assert(type(maximum) == "number" and maximum >= 1 and maximum % 1 == 0,
            "maximum must be a positive integer")
    end
    return { maximum = maximum or 10, owners = {}, count = 0 }
end

-- Claim an input id for a target after the caller has hit-tested it.
function M.capture(state, id, target)
    assert(valid_id(id), "pointer id must be a finite number or string")
    assert(target ~= nil, "capture target is required")
    if state.owners[id] ~= nil or state.count >= state.maximum then
        return false
    end
    state.owners[id] = target
    state.count = state.count + 1
    return true
end

-- Return the stable owner for movement/release events; never re-hit-test.
function M.owner(state, id)
    return state.owners[id]
end

function M.release(state, id)
    if state.owners[id] == nil then return nil end
    local target = state.owners[id]
    state.owners[id] = nil
    state.count = state.count - 1
    return target
end

function M.cancel_all(state)
    local cancelled = {}
    for id, target in pairs(state.owners) do
        cancelled[#cancelled + 1] = { id = id, target = target }
        state.owners[id] = nil
    end
    state.count = 0
    return cancelled
end

return M
