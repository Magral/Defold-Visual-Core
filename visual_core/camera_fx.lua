-- Independent visual camera state. All positions are in world units.
local M = {}
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<math.huge end
local function number(v, default, min)
    if v==nil then v=default end
    assert(finite(v) and (min==nil or v>=min), "invalid camera parameter")
    return v
end
function M.new(x,y,zoom)
    x,y,zoom=number(x,0),number(y,0),number(zoom,1,0.01)
    return {x=x,y=y,zoom=zoom,target_x=x,target_y=y,target_zoom=zoom,
        follow_rate=8,zoom_rate=9,elapsed=0,shake_left=0,shake_duration=1,
        amplitude=0,frequency=18,seed=0,punch_left=0,punch_duration=1,punch_amount=0}
end
function M.target(s,x,y,zoom)
    s.target_x,s.target_y=number(x,s.target_x),number(y,s.target_y)
    s.target_zoom=number(zoom,s.target_zoom,0.01)
end
function M.shake(s,amplitude,duration,frequency,seed)
    amplitude,duration=number(amplitude,8,0),number(duration,0.35,0.001)
    s.amplitude,s.shake_left,s.shake_duration=amplitude,duration,duration
    s.frequency,s.seed=number(frequency,18,0),number(seed,0)
end
function M.punch(s,amount,duration)
    s.punch_amount=number(amount,0.12,0)
    s.punch_duration=number(duration,0.35,0.001)
    s.punch_left=s.punch_duration
end
function M.step(s,dt)
    dt=number(dt,0,0)
    local follow=1-math.exp(-number(s.follow_rate,8,0)*dt)
    local zoom=1-math.exp(-number(s.zoom_rate,9,0)*dt)
    s.x=s.x+(s.target_x-s.x)*follow
    s.y=s.y+(s.target_y-s.y)*follow
    s.zoom=s.zoom+(s.target_zoom-s.zoom)*zoom
    s.elapsed=s.elapsed+dt
    s.shake_left=math.max(0,s.shake_left-dt)
    s.punch_left=math.max(0,s.punch_left-dt)
    local decay=(s.shake_left/s.shake_duration)^2*s.amplitude
    local phase=s.elapsed*s.frequency*2*math.pi
    local x=decay*(0.68*math.sin(phase+s.seed)+0.32*math.sin(phase*1.71+s.seed*2))
    local y=decay*(0.66*math.cos(phase*1.13+s.seed)+0.34*math.sin(phase*0.73-s.seed))
    local kick=s.punch_amount*(s.punch_left/s.punch_duration)^2
    return s.x+x,s.y+y,s.zoom*(1+kick),x,y
end
return M
