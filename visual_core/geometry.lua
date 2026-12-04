local M = {}
local TAU = math.pi * 2
local function finite(n)
    return type(n) == "number" and n == n and math.abs(n) < math.huge
end
local function point(p)
    assert(type(p) == "table" and finite(p[1]) and finite(p[2]), "expected finite {x, y} point")
    return p[1], p[2]
end
local function integer(n, low, high)
    return finite(n) and n % 1 == 0 and n >= low and n <= high
end


local function coordinates(...)
    for index = 1, select("#", ...) do
        assert(finite(select(index, ...)), "coordinates must be finite")
    end
end

local function radius(value)
    assert(finite(value) and value >= 0, "radius must be finite and non-negative")
end

function M.distance_squared(ax, ay, bx, by)
    coordinates(ax, ay, bx, by)
    local dx, dy = ax - bx, ay - by
    return dx * dx + dy * dy
end

function M.point_in_circle(x, y, cx, cy, r)
    coordinates(x, y, cx, cy)
    radius(r)
    local dx, dy = x - cx, y - cy
    return dx * dx + dy * dy <= r * r
end

function M.circles_overlap(ax, ay, ar, bx, by, br)
    coordinates(ax, ay, bx, by)
    radius(ar); radius(br)
    local dx, dy, sum = ax - bx, ay - by, ar + br
    return dx * dx + dy * dy <= sum * sum
end

-- Returns squared distance to the closest point and the segment parameter in 0..1.
function M.point_segment_distance_squared(px, py, ax, ay, bx, by)
    coordinates(px, py, ax, ay, bx, by)
    local dx, dy = bx - ax, by - ay
    local length_squared = dx * dx + dy * dy
    local t = length_squared > 0
        and math.max(0, math.min(1, ((px - ax) * dx + (py - ay) * dy) / length_squared))
        or 0
    local nearest_x, nearest_y = ax + dx * t, ay + dy * t
    local ox, oy = px - nearest_x, py - nearest_y
    return ox * ox + oy * oy, t
end

function M.segment_intersects_circle(ax, ay, bx, by, cx, cy, r)
    radius(r)
    local distance_squared = M.point_segment_distance_squared(cx, cy, ax, ay, bx, by)
    return distance_squared <= r * r
end

function M.circle_intersects_aabb(cx, cy, r, left, bottom, right, top)
    coordinates(cx, cy, left, bottom, right, top)
    radius(r)
    assert(left <= right and bottom <= top, "invalid AABB bounds")
    local nearest_x = math.max(left, math.min(right, cx))
    local nearest_y = math.max(bottom, math.min(top, cy))
    local dx, dy = cx - nearest_x, cy - nearest_y
    return dx * dx + dy * dy <= r * r
end

-- Reuses a flat array of x,y pairs. Segment i joins vertex i to i+1, wrapping at the end.
function M.ring(vertices, segments, radius, amplitude, phase)
    assert(integer(segments, 3, 128), "expected 3–128 segments")
    assert(finite(radius) and radius >= 0 and finite(amplitude) and amplitude >= 0 and amplitude <= 1, "invalid ring dimensions")
    assert(finite(phase), "invalid ring phase")
    for i = 0, segments - 1 do
        local angle = TAU * i / segments
        local r = radius * (1 + amplitude * math.sin(angle * 5 - phase))
        vertices[2 * i + 1] = r * math.cos(angle)
        vertices[2 * i + 2] = r * math.sin(angle)
    end
    for i = #vertices, 2 * segments + 1, -1 do vertices[i] = nil end
    return vertices
end

function M.cubic_bezier(p0, p1, p2, p3, t)
    local x0, y0 = point(p0); local x1, y1 = point(p1)
    local x2, y2 = point(p2); local x3, y3 = point(p3)
    assert(finite(t) and t >= 0 and t <= 1, "curve parameter must be in 0..1")
    local u = 1 - t
    local a, b, c, d = u*u*u, 3*u*u*t, 3*u*t*t, t*t*t
    return a*x0+b*x1+c*x2+d*x3, a*y0+b*y1+c*y2+d*y3
end

function M.catmull_rom(p0, p1, p2, p3, t, tension)
    local x0, y0 = point(p0); local x1, y1 = point(p1)
    local x2, y2 = point(p2); local x3, y3 = point(p3)
    assert(finite(t) and t >= 0 and t <= 1, "curve parameter must be in 0..1")
    if tension == nil then tension = 0.5 end
    assert(finite(tension) and tension >= 0 and tension <= 1, "tension must be in 0..1")
    local t2, t3 = t*t, t*t*t
    local h00, h10 = 2*t3-3*t2+1, t3-2*t2+t
    local h01, h11 = -2*t3+3*t2, t3-t2
    local scale = 1 - tension
    return h00*x1+h10*scale*(x2-x0)+h01*x2+h11*scale*(x3-x1),
        h00*y1+h10*scale*(y2-y0)+h01*y2+h11*scale*(y3-y1)
end

function M.sample_catmull(points, segments, closed, tension, vertices)
    assert(type(points) == "table" and #points >= 2 and #points <= 256, "expected 2..256 route points")
    assert(integer(segments, 1, 128), "expected 1..128 samples per segment")
    assert(closed == nil or type(closed) == "boolean", "closed must be boolean")
    if tension == nil then tension = 0.5 end
    assert(finite(tension) and tension >= 0 and tension <= 1, "tension must be in 0..1")
    vertices = vertices or {}
    local n, out = #points, 0
    local segment_count = closed and n or n - 1
    assert(segment_count * segments + (closed and 0 or 1) <= 16384, "too many curve samples")
    for i = 1, segment_count do
        local i1, i2 = i, i % n + 1
        local i0 = i == 1 and (closed and n or 1) or i - 1
        local i3 = i + 2 > n and (closed and (i + 2 - n) or n) or i + 2
        local p0, p1, p2, p3 = points[i0], points[i1], points[i2], points[i3]
        if not closed and i == 1 then
            local x1, y1 = point(p1); local x2, y2 = point(p2)
            p0 = {2*x1-x2, 2*y1-y2}
        end
        if not closed and i == segment_count then
            local x1, y1 = point(p1); local x2, y2 = point(p2)
            p3 = {2*x2-x1, 2*y2-y1}
        end
        for step = 0, segments - 1 do
            local x, y = M.catmull_rom(p0, p1, p2, p3, step / segments, tension)
            out=out+1; vertices[out]=x; out=out+1; vertices[out]=y
        end
    end
    if not closed then
        local x, y = point(points[n])
        out=out+1; vertices[out]=x; out=out+1; vertices[out]=y
    end
    for i = #vertices, out + 1, -1 do vertices[i] = nil end
    return vertices
end

function M.route(points, spacing, closed, vertices)
    assert(type(points) == "table" and #points >= 2 and #points <= 256, "expected 2..256 route points")
    assert(finite(spacing) and spacing > 0, "spacing must be positive")
    assert(closed == nil or type(closed) == "boolean", "closed must be boolean")
    local n, lengths, total = #points, {}, 0
    for i = 1, n do point(points[i]) end
    local count = closed and n or n - 1
    for i = 1, count do
        local j = i % n + 1
        local dx, dy = points[j][1]-points[i][1], points[j][2]-points[i][2]
        local length = math.sqrt(dx*dx+dy*dy)
        lengths[i], total = length, total+length
    end
    assert(total > 0, "route must have nonzero length")
    local samples = closed and math.max(1, math.ceil(total/spacing)) or math.floor(total/spacing)+1
    if not closed and samples < 2 then samples = 2 end
    assert(samples <= 4096, "route produces too many samples")
    vertices = vertices or {}
    local out, segment, before = 0, 1, 0
    for sample = 0, samples-1 do
        local distance = closed and (sample*total/samples)
            or (sample == samples-1 and total or math.min(sample*spacing, total))
        while segment < count and before+lengths[segment] < distance do
            before=before+lengths[segment]; segment=segment+1
        end
        local length=lengths[segment]
        local t=length>0 and math.max(0,math.min(1,(distance-before)/length)) or 0
        local j=segment%n+1
        local x=points[segment][1]+(points[j][1]-points[segment][1])*t
        local y=points[segment][2]+(points[j][2]-points[segment][2])*t
        out=out+1; vertices[out]=x; out=out+1; vertices[out]=y
    end
    for i = #vertices, out + 1, -1 do vertices[i] = nil end
    return vertices
end
-- Returns the nearest accepted point in a dense array and its squared distance.
-- Equal distances preserve array order.
function M.nearest_point(points, x, y, max_distance, accept)
    coordinates(x, y)
    assert(type(points) == "table", "expected candidate array")
    if max_distance ~= nil then radius(max_distance) end
    assert(accept == nil or type(accept) == "function", "accept must be a function")
    local limit_squared = max_distance and max_distance * max_distance or math.huge
    local best, best_squared
    for i = 1, #points do
        local candidate = points[i]
        assert(type(candidate) == "table", "expected candidate point")
        coordinates(candidate.x, candidate.y)
        if not accept or accept(candidate, i) then
            local dx, dy = candidate.x - x, candidate.y - y
            local distance_squared = dx * dx + dy * dy
            if distance_squared <= limit_squared
                and (best_squared == nil or distance_squared < best_squared) then
                best, best_squared = candidate, distance_squared
            end
        end
    end
    return best, best_squared
end

return M
