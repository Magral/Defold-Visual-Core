-- Deterministic screen-space label placement, independent of Defold and game state.
local M = {}
local abs, min, max, floor = math.abs, math.min, math.max, math.floor
local DIRECTIONS = {
    {"above",0,1}, {"below",0,-1}, {"right",1,0}, {"left",-1,0},
    {"upper_right",1,1}, {"upper_left",-1,1}, {"lower_right",1,-1}, {"lower_left",-1,-1},
}
local function finite(n)
    return type(n) == "number" and n == n and abs(n) < math.huge
end
local function number(n, default, low, high)
    if n == nil then n = default end
    assert(finite(n) and n >= low and n <= high, "invalid label layout number")
    return n
end
local function rect(r)
    assert(type(r) == "table" and finite(r.left) and finite(r.right)
        and finite(r.bottom) and finite(r.top) and r.left <= r.right and r.bottom <= r.top,
        "expected rectangle: left, right, bottom, top")
    return r
end
local function overlaps(a,b,padding)
    return a.left < b.right + padding and a.right > b.left - padding
        and a.bottom < b.top + padding and a.top > b.bottom - padding
end
local function inside(a,b)
    return a.left >= b.left and a.right <= b.right and a.bottom >= b.bottom and a.top <= b.top
end
local function clamp(n,lo,hi) return max(lo,min(hi,n)) end

-- Bounded grid: large HUD obstacles and dense scenes cannot create unbounded buckets.
local function grid(bounds, padding)
    local columns, rows = 16, 16
    local cell_x = (bounds.right-bounds.left)/columns
    local cell_y = (bounds.top-bounds.bottom)/rows
    local buckets, visited, stamp = {}, {}, 0
    local function range(r, p)
        return clamp(floor((r.left-p-bounds.left)/cell_x),0,columns-1),
            clamp(floor((r.right+p-bounds.left)/cell_x),0,columns-1),
            clamp(floor((r.bottom-p-bounds.bottom)/cell_y),0,rows-1),
            clamp(floor((r.top+p-bounds.bottom)/cell_y),0,rows-1)
    end
    local function insert(r)
        local x0,x1,y0,y1 = range(r,0)
        for y=y0,y1 do
            for x=x0,x1 do
                local index = y*columns+x+1
                local bucket = buckets[index]
                if not bucket then bucket={}; buckets[index]=bucket end
                bucket[#bucket+1]=r
            end
        end
    end
    local function blocked(r)
        stamp=stamp+1
        local x0,x1,y0,y1=range(r,padding)
        for y=y0,y1 do
            for x=x0,x1 do
                local bucket=buckets[y*columns+x+1]
                if bucket then
                    for i=1,#bucket do
                        local other=bucket[i]
                        if visited[other]~=stamp then
                            visited[other]=stamp
                            if overlaps(r,other,padding) then return true end
                        end
                    end
                end
            end
        end
        return false
    end
    return insert,blocked
end

-- labels: dense array of {id, x, y, width, height, priority?, radius_x?, radius_y?, gap?}.
-- obstacles: dense array of rectangles, in the same coordinate system as bounds.
-- options.previous: previous result.by_id; valid previous direction wins to reduce flicker.
-- Returns placements in input order, a map by id, and visible/hidden counts.
function M.solve(labels, obstacles, bounds, options)
    assert(type(labels)=="table" and #labels<=512, "expected at most 512 labels")
    obstacles=obstacles or {}
    assert(type(obstacles)=="table" and #obstacles<=512, "expected at most 512 obstacles")
    bounds=rect(bounds)
    assert(bounds.right>bounds.left and bounds.top>bounds.bottom, "empty layout bounds")
    options=options or {}
    local padding=number(options.padding,4,0,4096)
    local gap=number(options.gap,6,0,4096)
    local limit=number(options.max_visible,128,0,512)
    assert(limit%1==0,"max_visible must be an integer")
    local previous=options.previous or {}
    assert(type(previous)=="table","previous must be a placement map")
    local insert,blocked=grid(bounds,padding)
    for i=1,#obstacles do insert(rect(obstacles[i])) end
    local ranked, seen={},{}
    local result={placements={},by_id={},visible=0,hidden=0}
    for i=1,#labels do
        local l=labels[i]
        assert(type(l)=="table" and (type(l.id)=="string" or finite(l.id)), "label requires a string or numeric id")
        assert(not seen[l.id],"duplicate label id")
        seen[l.id]=true
        assert(finite(l.x) and finite(l.y) and finite(l.width) and l.width>0
            and finite(l.height) and l.height>0, "invalid label geometry")
        ranked[i]={label=l,index=i,priority=number(l.priority,0,-1e9,1e9),
            rx=number(l.radius_x,0,0,1e9), ry=number(l.radius_y,0,0,1e9),
            gap=number(l.gap,gap,0,4096)}
    end
    table.sort(ranked,function(a,b)
        if a.priority~=b.priority then return a.priority>b.priority end
        local aid,bid=a.label.id,b.label.id
        if type(aid)~=type(bid) then return type(aid)<type(bid) end
        return aid<bid
    end)
    for _,entry in ipairs(ranked) do
        local l=entry.label
        local placement={id=l.id,visible=false,reason="blocked"}
        if result.visible>=limit then
            placement.reason="budget"
        else
            local prior=previous[l.id]
            local prior_slot=type(prior)=="table" and prior.visible and prior.slot or nil
            local function try(direction)
                local dx,dy=direction[2],direction[3]
                local x=l.x+dx*(entry.rx+entry.gap+l.width*0.5)
                local y=l.y+dy*(entry.ry+entry.gap+l.height*0.5)
                local r={left=x-l.width*0.5,right=x+l.width*0.5,
                    bottom=y-l.height*0.5,top=y+l.height*0.5}
                if not inside(r,bounds) or blocked(r) then return false end
                placement={id=l.id,visible=true,x=x,y=y,slot=direction[1],rect=r,
                    leader_x=clamp(l.x,r.left,r.right),leader_y=clamp(l.y,r.bottom,r.top)}
                insert(r)
                return true
            end
            if prior_slot then
                for _,d in ipairs(DIRECTIONS) do
                    if d[1]==prior_slot then try(d); break end
                end
            end
            if not placement.visible then
                for _,d in ipairs(DIRECTIONS) do
                    if d[1]~=prior_slot and try(d) then break end
                end
            end
        end
        if placement.visible then result.visible=result.visible+1
        else result.hidden=result.hidden+1 end
        result.placements[entry.index]=placement
        result.by_id[l.id]=placement
    end
    return result
end

return M
