-- Deterministic, forkable pseudo-random streams for procedural visuals.
-- Forked streams never consume or alter the parent stream.
local M = {}
local RNG = {}
RNG.__index = RNG

local MODULUS = 2147483647
local MULTIPLIER = 48271

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function normalize_seed(seed)
    assert(finite(seed), "seed must be a finite number")
    return math.floor(seed) % (MODULUS - 1) + 1
end

local function integer(value)
    return finite(value) and value % 1 == 0
end

-- Stable hash for numeric or string labels. It does not use math.random.
function M.hash(seed, label)
    assert(type(label) == "string" or type(label) == "number" or type(label) == "boolean",
        "hash label must be a string, number, or boolean")
    local state = normalize_seed(seed)
    local source = type(label) .. ":" .. tostring(label)
    for index = 1, #source do
        state = (state * 33 + source:byte(index) * 97 + index * 17) % (MODULUS - 1)
    end
    return state + 1
end

function M.new(seed)
    local value = normalize_seed(seed)
    return setmetatable({ state = value, origin = value }, RNG)
end

function RNG:next_integer()
    self.state = self.state * MULTIPLIER % MODULUS
    return self.state
end

function RNG:float(minimum, maximum)
    minimum = minimum == nil and 0 or minimum
    maximum = maximum == nil and 1 or maximum
    assert(finite(minimum) and finite(maximum) and maximum >= minimum,
        "invalid random float range")
    local unit = (self:next_integer() - 1) / (MODULUS - 1)
    return minimum + (maximum - minimum) * unit
end

function RNG:integer(minimum, maximum)
    assert(integer(minimum) and integer(maximum) and maximum >= minimum,
        "random integer bounds must be ordered integers")
    local span = maximum - minimum + 1
    return minimum + math.floor((self:next_integer() - 1) / (MODULUS - 1) * span)
end

function RNG:chance(probability)
    assert(finite(probability) and probability >= 0 and probability <= 1,
        "probability must be in 0..1")
    return self:float() < probability
end

function RNG:sign()
    return self:chance(0.5) and 1 or -1
end

function RNG:pick(values)
    assert(type(values) == "table" and #values > 0, "pick expects a non-empty array")
    return values[self:integer(1, #values)]
end

function RNG:shuffle(values)
    assert(type(values) == "table", "shuffle expects an array")
    local result = {}
    for index = 1, #values do result[index] = values[index] end
    for index = #result, 2, -1 do
        local other = self:integer(1, index)
        result[index], result[other] = result[other], result[index]
    end
    return result
end

function RNG:fork(label)
    return M.new(M.hash(self.origin, label))
end

function RNG:clone()
    local copy = M.new(self.origin)
    copy.state = self.state
    return copy
end

return M
