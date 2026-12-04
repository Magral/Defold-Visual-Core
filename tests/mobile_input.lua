local Capture = require "visual_core.pointer_capture"
local Joystick = require "visual_core.virtual_joystick"
local Gestures = require "visual_core.touch_gestures"

local capture = Capture.new(2)
local left, right = {}, {}
assert(Capture.capture(capture, 1, left))
assert(Capture.capture(capture, "touch-2", right))
assert(not Capture.capture(capture, 3, {}))
assert(Capture.owner(capture, 1) == left)
assert(Capture.release(capture, 1) == left)
assert(Capture.owner(capture, 1) == nil)
assert(Capture.capture(capture, 3, left))
local cancelled = Capture.cancel_all(capture)
assert(#cancelled == 2 and capture.count == 0)

local x, y, magnitude = Joystick.direction(50, 50, 50, 50, 40, 0.2)
assert(x == 0 and y == 0 and magnitude == 0)
x, y, magnitude = Joystick.direction(90, 50, 50, 50, 40, 0.2)
assert(math.abs(x - 1) < 1e-8 and y == 0 and magnitude == 1)
x, y, magnitude = Joystick.direction(50, 70, 50, 50, 40, 0.2)
assert(x == 0 and y > 0 and magnitude > 0 and magnitude < 1)
assert(not pcall(Joystick.direction, 1, 1, 0, 0, 0))
assert(not pcall(Joystick.direction, 1, 1, 0, 0, 10, 1))

local gestures = Gestures.new()
assert(Gestures.feed(gestures, "began", 1, 10, 10, 0) == nil)
local tap = Gestures.feed(gestures, "ended", 1, 12, 11, 0.1)
assert(tap.type == "tap" and tap.id == 1)
Gestures.feed(gestures, "began", 2, 0, 0, 1)
local swipe = Gestures.feed(gestures, "ended", 2, 40, 0, 1.2)
assert(swipe.type == "swipe" and swipe.dx == 40)
Gestures.feed(gestures, "began", 3, 0, 0, 2)
Gestures.feed(gestures, "began", 4, 20, 0, 2)
local pinch = Gestures.feed(gestures, "moved", 4, 30, 0, 2.1)
assert(pinch.type == "pinch" and pinch.scale > 1)
assert(Gestures.feed(gestures, "cancelled", 3, 0, 0, 2.2).type == "cancel")
assert(not pcall(Gestures.feed, gestures, "unknown", 1, 0, 0, 0))

print("PASS mobile input: capture, gestures and virtual joystick")
