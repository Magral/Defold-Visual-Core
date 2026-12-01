local M = {}

function M.new(create, maximum)
    assert(type(create) == "function", "gui_pool.new expects a node factory")
    if maximum ~= nil then
        assert(type(maximum) == "number" and maximum >= 0 and maximum % 1 == 0,
            "maximum must be a non-negative integer")
    end
    return {
        create = create,
        maximum = maximum,
        slots = {},
        count = 0,
        created = 0,
    }
end

function M.take(group)
    local index = group.count + 1
    if group.maximum and index > group.maximum then
        return nil
    end

    local slot = group.slots[index]
    if not slot then
        local node = group.create(group, index)
        assert(node ~= nil, "GUI node factory returned nil")
        gui.set_enabled(node, true)
        slot = { node = node, enabled = true }
        group.slots[index] = slot
        group.created = group.created + 1
    elseif not slot.enabled then
        gui.set_enabled(slot.node, true)
        slot.enabled = true
    end

    group.count = index
    return slot
end

function M.finish(group)
    for index = group.count + 1, #group.slots do
        local slot = group.slots[index]
        if slot.enabled then
            gui.set_enabled(slot.node, false)
            slot.enabled = false
        end
    end
    group.count = 0
end

function M.capacity(group)
    return #group.slots
end

return M
