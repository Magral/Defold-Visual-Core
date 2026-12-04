local Queue = require "visual_core.work_queue"

assert(not pcall(Queue.new, 0))
local queue = Queue.new(3)
local order = {}
local remaining = 2
local first = Queue.enqueue(queue, function(budget)
    order[#order + 1] = "chunk"
    local used = math.min(remaining, budget)
    remaining = remaining - used
    return remaining == 0, used
end)
local second = Queue.enqueue(queue, function()
    order[#order + 1] = "next"
    return true, 1
end)
local third = Queue.enqueue(queue, function() return true, 1 end)
assert(first == 1 and second == 2 and third == 3)
assert(Queue.enqueue(queue, function() return true, 1 end) == false)
assert(Queue.pending(queue) == 3)

local used, completed, pending = Queue.run(queue, 1, 1)
assert(used == 1 and completed == 0 and pending == 3)
assert(Queue.cancel(queue, third) and not Queue.cancel(queue, third))
used, completed, pending = Queue.run(queue, 1, 1)
assert(used == 1 and completed == 1 and pending == 1)
used, completed, pending = Queue.run(queue, 2, 2)
assert(used == 1 and completed == 1 and pending == 0)
assert(order[1] == "chunk" and order[2] == "next" and order[3] == "chunk")
assert(Queue.run(queue, 0) == 0)
local invalid = Queue.new(1)
Queue.enqueue(invalid, function() return false, 0 end)
assert(not pcall(Queue.run, invalid, 1))
assert(Queue.pending(invalid) == 0)

local churn = Queue.new(2)
for _ = 1, 100 do
    local id = Queue.enqueue(churn, function() return true, 1 end)
    assert(Queue.cancel(churn, id))
    assert(churn.tail <= churn.capacity)
end

local reentrant = Queue.new(1)
Queue.enqueue(reentrant, function()
    assert(not pcall(Queue.run, reentrant, 1))
    return true, 1
end)
assert(Queue.run(reentrant, 1) == 1)

local failing = Queue.new(1)
Queue.enqueue(failing, function() error("task failure") end)
assert(not pcall(Queue.run, failing, 1))
assert(Queue.pending(failing) == 0)
print("PASS work queue: bounded capacity, fair slices, cancellation and errors")
