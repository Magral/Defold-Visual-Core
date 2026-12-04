-- Adapter-driven two-slot save journal with read-back verification.
local M = {}
local Store = {}
Store.__index = Store

local FORMAT_VERSION = 1
local MAX_REVISION = 2147483646
local MAX_DEPTH = 64
local MAX_NODES = 100000

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function valid_revision(value)
    return finite(value) and value % 1 == 0 and value >= 1 and value <= MAX_REVISION
end

local function valid_payload(store, payload, revision)
    if type(payload) ~= "table" then return false end
    if not store.validate then return true end
    local ok, accepted = pcall(store.validate, payload, revision)
    return ok and accepted == true
end

local function equal_tables(a, b)
    local seen, nodes = {}, 0
    local function equal(left, right, depth)
        if type(left) ~= type(right) then return false end
        if type(left) ~= "table" then return left == right end
        if depth > MAX_DEPTH then return false end
        if seen[left] ~= nil then return seen[left] == right end
        seen[left] = right
        nodes = nodes + 1
        if nodes > MAX_NODES then return false end
        for key, value in pairs(left) do
            local kind = type(key)
            if kind ~= "string" and kind ~= "number" then return false end
            if right[key] == nil or not equal(value, right[key], depth + 1) then return false end
        end
        for key in pairs(right) do
            if left[key] == nil then return false end
        end
        return true
    end
    return equal(a, b, 0)
end

local function payloads_equal(store, expected, actual)
    if not store.equals then return equal_tables(expected, actual) end
    local ok, same = pcall(store.equals, expected, actual)
    return ok and same == true
end

function M.new(backend, paths, options)
    assert(type(backend) == "table" and type(backend.load) == "function"
        and type(backend.save) == "function", "backend must provide load and save")
    assert(type(paths) == "table" and #paths == 2 and
        type(paths[1]) == "string" and #paths[1] > 0 and
        type(paths[2]) == "string" and #paths[2] > 0 and paths[1] ~= paths[2],
        "expected two distinct save paths")
    options = options or {}
    assert(type(options) == "table", "options must be a table")
    assert(options.validate == nil or type(options.validate) == "function",
        "validate must be a function")
    assert(options.equals == nil or type(options.equals) == "function",
        "equals must be a function")
    return setmetatable({
        backend = backend,
        paths = { paths[1], paths[2] },
        validate = options.validate,
        equals = options.equals,
        revision = 0,
        active_slot = nil,
        loaded = false,
    }, Store)
end

function Store:_candidate(index)
    local ok, record = pcall(self.backend.load, self.paths[index])
    if not ok or type(record) ~= "table" or record.format ~= FORMAT_VERSION
        or not valid_revision(record.revision)
        or not valid_payload(self, record.payload, record.revision) then
        return nil
    end
    return record
end

function Store:load()
    local first, second = self:_candidate(1), self:_candidate(2)
    local chosen, slot
    if first and (not second or first.revision >= second.revision) then
        chosen, slot = first, 1
    elseif second then
        chosen, slot = second, 2
    end
    self.loaded = true
    self.revision = chosen and chosen.revision or 0
    self.active_slot = slot
    if not chosen then return nil, 0, nil end
    return chosen.payload, chosen.revision, slot
end

function Store:save(payload)
    if not self.loaded then self:load() end
    if self.revision >= MAX_REVISION then return false, "revision_limit" end
    local next_revision = self.revision + 1
    if not valid_payload(self, payload, next_revision) then return false, "invalid_payload" end

    local slot = self.active_slot == 1 and 2 or 1
    local record = { format = FORMAT_VERSION, revision = next_revision, payload = payload }
    local ok, saved = pcall(self.backend.save, self.paths[slot], record)
    if not ok or saved ~= true then return false, "write_failed" end
    local written = self:_candidate(slot)
    if not written or written.revision ~= next_revision
        or not payloads_equal(self, payload, written.payload) then
        return false, "verify_failed"
    end
    self.revision, self.active_slot = next_revision, slot
    return true, next_revision, slot
end

function Store:committed()
    return self.revision, self.active_slot
end

return M