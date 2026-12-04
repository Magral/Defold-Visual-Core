local M = {}

local function valid_capacity(value)
    return type(value) == "number" and value == value and value < math.huge
        and value >= 0 and value % 1 == 0
end

function M.new(factory, maximum, prepare)
    assert(type(factory) == "function", "object_pool.new expects a factory")
    assert(valid_capacity(maximum), "maximum must be a non-negative integer")
    assert(prepare == nil or type(prepare) == "function",
        "prepare must be a function")

    return {
        factory = factory,
        maximum = maximum,
        prepare = prepare,
        available_objects = {},
        active_objects = {},
        known_objects = {},
        created = 0,
        leased = 0,
        busy = false,
    }
end

local function validate(state)
    assert(type(state) == "table" and type(state.factory) == "function"
        and type(state.maximum) == "number", "invalid object pool")
end

function M.take(state)
    validate(state)
    assert(not state.busy, "object pool cannot be used recursively")
    state.busy = true

    local object
    local available = state.available_objects
    if #available > 0 then
        object = available[#available]
        available[#available] = nil
    elseif state.created < state.maximum then
        local ok, result = pcall(state.factory)
        if not ok then
            state.busy = false
            error(result, 0)
        end
        object = result
        if object == nil then
            state.busy = false
            error("object pool factory returned nil", 0)
        end
        if state.known_objects[object] then
            state.busy = false
            error("object pool factory returned a duplicate object", 0)
        end
        state.known_objects[object] = true
        state.created = state.created + 1
    else
        state.busy = false
        return nil
    end

    state.active_objects[object] = true
    state.leased = state.leased + 1
    if state.prepare then
        local ok, err = pcall(state.prepare, object)
        if not ok then
            state.active_objects[object] = nil
            state.leased = state.leased - 1
            available[#available + 1] = object
            state.busy = false
            error(err, 0)
        end
    end

    state.busy = false
    return object
end

function M.release(state, object)
    validate(state)
    assert(not state.busy, "object pool cannot be used recursively")
    if not state.active_objects[object] then return false end

    state.active_objects[object] = nil
    state.leased = state.leased - 1
    local available = state.available_objects
    available[#available + 1] = object
    return true
end

function M.stats(state)
    validate(state)
    return state.created, state.leased, #state.available_objects
end

return M
