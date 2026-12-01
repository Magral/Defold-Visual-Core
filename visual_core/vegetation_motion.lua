-- Deterministic wind response for stems, grass blades and underwater fronds.
local M={}
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<math.huge end
function M.sway(time,wind,amplitude,phase,frequency)
    wind=wind or 1
    amplitude=amplitude or 1
    phase=phase or 0
    frequency=frequency or 1.7
    for _,v in ipairs({time,wind,amplitude,phase,frequency}) do
        assert(finite(v),"vegetation sway parameters must be finite")
    end
    assert(math.abs(wind)<=2 and amplitude>=0 and amplitude<=2 and frequency>0 and frequency<=12,
        "vegetation sway parameters out of range")
    local gust=math.sin(time*frequency+phase)*0.72+
        math.sin(time*frequency*1.73+phase*1.31)*0.28
    local bend=gust*wind*amplitude
    return bend*13,bend*7
end
-- Returns cumulative horizontal offsets (in segment lengths) and local
-- rotations (degrees) for a root-to-tip articulated stem.
function M.chain(time,wind,amplitude,segments,phase,frequency)
    wind=wind or 1
    amplitude=amplitude or 1
    phase=phase or 0
    frequency=frequency or 1.2
    for _,v in ipairs({time,wind,amplitude,phase,frequency}) do
        assert(finite(v),"vegetation chain parameters must be finite")
    end
    assert(math.abs(wind)<=2 and amplitude>=0 and amplitude<=2 and
        frequency>0 and frequency<=12,"vegetation chain parameters out of range")
    assert(type(segments)=="number" and segments%1==0 and segments>=1 and segments<=32,
        "vegetation chain requires 1..32 segments")
    local offsets,angles={},{}
    local offset=0
    for i=1,segments do
        local progress=i/segments
        local lag=(1-progress)*0.9
        local gust=math.sin(time*frequency-lag+phase)*0.72+
            math.sin(time*frequency*1.73-lag*1.31+phase*1.31)*0.28
        local angle=gust*wind*amplitude*progress*12
        offset=offset+math.sin(angle*math.pi/180)
        offsets[i],angles[i]=offset,angle
    end
    return offsets,angles
end

function M.batch(time,wind,stems)
    assert(type(stems)=="table" and #stems<=256,"expected up to 256 stems")
    local offsets,angles={},{}
    for i,stem in ipairs(stems) do
        assert(type(stem)=="table","invalid stem")
        offsets[i],angles[i]=M.sway(time,wind,stem.amplitude or 1,stem.phase or i*0.73,stem.frequency or 1.7)
    end
    return offsets,angles
end
return M
