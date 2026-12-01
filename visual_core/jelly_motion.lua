local Jelly = {}
Jelly.__index = Jelly

local PI = math.pi
local TAU = 2 * PI

local function atan2(y, x)
    if math.atan2 then
        return math.atan2(y, x)
    end
    if x > 0 then return math.atan(y / x) end
    if x < 0 and y >= 0 then return math.atan(y / x) + PI end
    if x < 0 and y < 0 then return math.atan(y / x) - PI end
    if y > 0 then return PI * 0.5 end
    if y < 0 then return -PI * 0.5 end
    return 0
end

local function limit(x, y, maximum)
    local squared = x * x + y * y
    if squared <= maximum * maximum then
        return x, y
    end
    local factor = maximum / math.sqrt(squared)
    return x * factor, y * factor
end

function Jelly.new(angle)
    angle = angle or 0
    return setmetatable({
        rest_angle = angle,
        angle = angle,
        clock = 0,
        speed = 0,
        strain_x = 0,
        strain_y = 0,
        strain_vx = 0,
        strain_vy = 0,
        lag_x = 0,
        lag_y = 0,
        lag_vx = 0,
        lag_vy = 0,
    }, Jelly)
end

function Jelly:turn()
    return (self.angle - self.rest_angle + PI) % TAU - PI
end

function Jelly:step(dt, vx, vy)
    dt = math.min(0.25, math.max(0, dt or 0))
    vx, vy = limit(vx or 0, vy or 0, 320)
    local speed = math.min(math.sqrt(vx * vx + vy * vy) / 145, 1.25)
    local target_x, target_y, heading = 0, 0, self.angle

    if speed > 0.01 then
        heading = atan2(vy, vx)
        target_x = math.cos(heading * 2) * 0.19 * speed
        target_y = math.sin(heading * 2) * 0.19 * speed
    end

    local trail_x, trail_y = -vx * (0.07 / 145), -vy * (0.07 / 145)
    local count = math.max(1, math.ceil(dt * 120))
    local h = dt / count
    local turn = 1 - math.exp(-h * 9)
    local ease = 1 - math.exp(-h * 8)

    for _ = 1, count do
        if speed > 0.025 then
            self.angle = self.angle + ((heading - self.angle + PI) % TAU - PI) * turn
        end

        self.strain_vx = self.strain_vx
            + ((target_x - self.strain_x) * 210 - self.strain_vx * 12) * h
        self.strain_vy = self.strain_vy
            + ((target_y - self.strain_y) * 210 - self.strain_vy * 12) * h
        self.strain_x, self.strain_y = limit(
            self.strain_x + self.strain_vx * h,
            self.strain_y + self.strain_vy * h, 0.28)

        self.lag_vx = self.lag_vx + ((trail_x - self.lag_x) * 105 - self.lag_vx * 11) * h
        self.lag_vy = self.lag_vy + ((trail_y - self.lag_y) * 105 - self.lag_vy * 11) * h
        self.lag_x, self.lag_y = limit(
            self.lag_x + self.lag_vx * h,
            self.lag_y + self.lag_vy * h, 0.14)

        self.speed = self.speed + (speed - self.speed) * ease
    end

    self.clock = self.clock + dt
end

return Jelly
