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
