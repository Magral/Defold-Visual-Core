local M = {}
local TAU = math.pi * 2

-- Reuses a flat array of x,y pairs. Segment i joins vertex i to i+1, wrapping at the end.
function M.ring(vertices, segments, radius, amplitude, phase)
    assert(segments >= 3 and segments <= 128 and segments % 1 == 0, "expected 3–128 segments")
    assert(radius >= 0 and amplitude >= 0 and amplitude <= 1, "invalid ring dimensions")
    for i = 0, segments - 1 do
        local angle = TAU * i / segments
        local r = radius * (1 + amplitude * math.sin(angle * 5 - phase))
        vertices[2 * i + 1] = r * math.cos(angle)
        vertices[2 * i + 2] = r * math.sin(angle)
    end
    for i = #vertices, 2 * segments + 1, -1 do
        vertices[i] = nil
    end
    return vertices
end

return M
