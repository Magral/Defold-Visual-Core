-- Deterministic placement of reusable flora sprites in a bounded 2D area.
local M={}
local MOD=2147483647
local DEFAULT_KINDS={"tree","fern","mushroom","crystal"}

local function finite(v)
    return type(v)=="number" and v==v and math.abs(v)<math.huge
end
local function integer(v,lo,hi)
    return finite(v) and v%1==0 and v>=lo and v<=hi
end
local function random(state)
    state.value=state.value*48271%MOD
    return state.value/MOD
end
local function validate(seed,width,height,options)
    assert(integer(seed,-2147483648,2147483647),"invalid vegetation field seed")
    assert(integer(width,1,8192) and integer(height,1,8192),"invalid vegetation field bounds")
    assert(type(options)=="table","vegetation field options must be a table")
    local count=options.count==nil and 32 or options.count
    local margin=options.margin or 0
    local min_distance=options.min_distance or 0
    local cluster=options.cluster or 0
    local scale_min=options.scale_min or 0.75
    local scale_max=options.scale_max or 1.25
    assert(integer(count,0,512),"vegetation count must be 0..512")
    assert(finite(margin) and margin>=0 and margin*2<math.min(width,height),"invalid vegetation margin")
    assert(finite(min_distance) and min_distance>=0 and min_distance<=512,"invalid vegetation spacing")
    assert(finite(cluster) and cluster>=0 and cluster<=1,"vegetation cluster must be 0..1")
    assert(finite(scale_min) and finite(scale_max) and scale_min>=0.1 and scale_max<=4 and scale_min<=scale_max,
        "invalid vegetation scale range")
    local kinds=options.kinds or DEFAULT_KINDS
    assert(type(kinds)=="table" and #kinds>=1 and #kinds<=16,"expected 1..16 vegetation kinds")
    for _,kind in ipairs(kinds) do
        assert(type(kind)=="string" and kind~="","vegetation kind must be a non-empty string")
    end
    return count,margin,min_distance,cluster,scale_min,scale_max,kinds
end

function M.generate(seed,width,height,options)
    options=options or {}
    local count,margin,min_distance,cluster,scale_min,scale_max,kinds=
        validate(seed,width,height,options)
    local placements={}
    if count==0 then return placements,0 end
    local rng={value=math.floor(seed)%(MOD-1)+1}
    local left,right=margin,width-margin
    local top,bottom=margin,height-margin
    local centers={}
    if cluster>0 then
        local center_count=math.max(1,math.min(64,math.ceil(math.sqrt(count)*(1.2-cluster*0.35))))
        for i=1,center_count do
            centers[i]={x=left+random(rng)*(right-left),y=top+random(rng)*(bottom-top)}
        end
    end
    local cells={}
    local distance_squared=min_distance*min_distance
    local function available(x,y)
        if min_distance==0 then return true,nil,nil end
        local cx,cy=math.floor(x/min_distance),math.floor(y/min_distance)
        for gy=cy-1,cy+1 do
            for gx=cx-1,cx+1 do
                local bucket=cells[gx..":"..gy]
                if bucket then
                    for _,point in ipairs(bucket) do
                        local dx,dy=point.x-x,point.y-y
                        if dx*dx+dy*dy<distance_squared then return false end
                    end
                end
            end
        end
        return true,cx,cy
    end
    local attempts=0
    local maximum_attempts=math.max(64,count*32)
    while #placements<count and attempts<maximum_attempts do
        attempts=attempts+1
        local x,y
        if cluster>0 then
            local center=centers[math.floor(random(rng)*#centers)+1]
            local angle=random(rng)*math.pi*2
            local radius=math.sqrt(random(rng))*cluster*math.min(width,height)*0.22
            x=center.x+math.cos(angle)*radius
            y=center.y+math.sin(angle)*radius
        else
            x=left+random(rng)*(right-left)
            y=top+random(rng)*(bottom-top)
        end
        if x>=left and x<=right and y>=top and y<=bottom then
            local accepted,cx,cy=available(x,y)
            if accepted then
                local index=#placements+1
                local kind=kinds[math.floor(random(rng)*#kinds)+1]
                local scale=scale_min+random(rng)*(scale_max-scale_min)
                placements[index]={
                    id=index,x=x,y=y,kind=kind,scale=scale,
                    rotation=(random(rng)*2-1)*180,
                    phase=random(rng)*math.pi*2,
                    flip=random(rng)<0.5,
                }
                if cx then
                    local key=cx..":"..cy
                    cells[key]=cells[key] or {}
                    cells[key][#cells[key]+1]=placements[index]
                end
            end
        end
    end
    return placements,#placements
end

return M
