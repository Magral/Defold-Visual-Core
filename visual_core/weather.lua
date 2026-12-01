-- Bounded deterministic weather field for rain, snow, sand and drifting spores.
local M={}
local MOD=2147483647
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<math.huge end
local function integer(v,lo,hi) return finite(v) and v%1==0 and v>=lo and v<=hi end
local function random(state)
    state.seed=state.seed*48271%MOD
    return state.seed/MOD
end
local function reset_particle(state,p,initial)
    local r=random(state)
    if state.kind=="rain" then
        p.x=r*state.width
        p.y=initial and random(state)*state.height or state.height+random(state)*24
        p.vx=18+random(state)*32
        p.vy=-(230+random(state)*150)
        p.length=8+random(state)*11
        p.size=1.1+random(state)*0.8
        p.alpha=0.48+random(state)*0.42
    elseif state.kind=="snow" then
        p.x=r*state.width
        p.y=initial and random(state)*state.height or state.height+random(state)*18
        p.vx=(random(state)-0.5)*17
        p.vy=-(16+random(state)*30)
        p.length=2.2+random(state)*2.8
        p.size=p.length
        p.alpha=0.55+random(state)*0.4
    elseif state.kind=="sandstorm" then
        p.x=initial and random(state)*state.width or -random(state)*24
        p.y=random(state)*state.height
        p.vx=65+random(state)*105
        p.vy=(random(state)-0.5)*18
        p.length=7+random(state)*16
        p.size=1+random(state)*1.3
        p.alpha=0.28+random(state)*0.45
    else -- spores float upward with a gentle lateral drift.
        p.x=r*state.width
        p.y=initial and random(state)*state.height or -random(state)*18
        p.vx=(random(state)-0.5)*9
        p.vy=12+random(state)*25
        p.length=2+random(state)*3
        p.size=p.length
        p.alpha=0.42+random(state)*0.48
    end
    p.phase=random(state)*math.pi*2
    p.frequency=0.7+random(state)*1.8
end
function M.new(seed,kind,capacity,width,height)
    assert(integer(seed,-2147483648,2147483647),"invalid weather seed")
    assert(kind=="rain" or kind=="snow" or kind=="sandstorm" or kind=="spores","unknown weather kind")
    assert(integer(capacity,0,128),"weather capacity must be 0..128")
    assert(integer(width,32,2048) and integer(height,32,2048),"invalid weather bounds")
    local state={seed=math.floor(seed)% (MOD-1)+1,kind=kind,capacity=capacity,count=capacity,
        width=width,height=height,time=0,particles={}}
    for i=1,capacity do
        local p={}
        state.particles[i]=p
        reset_particle(state,p,true)
    end
    return state
end
function M.visible_count(state,intensity)
    assert(type(state)=="table" and integer(state.count,0,128),"invalid weather state")
    intensity=intensity==nil and 1 or intensity
    assert(finite(intensity) and intensity>=0 and intensity<=1,"weather intensity must be 0..1")
    return math.floor(state.count*intensity+0.5)
end

function M.update(state,dt,wind)
    assert(type(state)=="table" and state.particles and state.kind,"invalid weather state")
    wind=wind or 0
    assert(finite(dt) and dt>=0 and dt<=1 and finite(wind) and math.abs(wind)<=200,"invalid weather step")
    state.time=state.time+dt
    for i=1,state.count do
        local p=state.particles[i]
        local sway=math.sin(state.time*p.frequency+p.phase)
        local wind_scale=state.kind=="rain" and 0.32 or state.kind=="snow" and 0.72 or state.kind=="sandstorm" and 1 or 0.28
        p.x=p.x+(p.vx+wind*wind_scale+sway*(state.kind=="snow" and 5 or 2))*dt
        p.y=p.y+p.vy*dt
        if state.kind=="rain" or state.kind=="snow" then
            if p.y < -24 then reset_particle(state,p,false) end
            if p.x < -24 then p.x=state.width+16
            elseif p.x>state.width+24 then p.x=-16 end
        elseif state.kind=="sandstorm" then
            if p.x>state.width+24 then reset_particle(state,p,false) end
            if p.y < -16 then p.y=state.height+8
            elseif p.y>state.height+16 then p.y=-8 end
        else
            if p.y>state.height+18 then reset_particle(state,p,false) end
            if p.x < -16 then p.x=state.width+8
            elseif p.x>state.width+16 then p.x=-8 end
        end
    end
    return state
end
return M
