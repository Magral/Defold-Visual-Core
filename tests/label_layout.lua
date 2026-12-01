local Layout=require "visual_core.label_layout"
local bounds={left=0,right=320,bottom=0,top=180}
local function label(id,x,y,priority)
    return {id=id,x=x,y=y,width=48,height=18,radius_x=8,radius_y=8,priority=priority}
end
local function overlap(a,b,p)
    return a.left<b.right+p and a.right>b.left-p and a.bottom<b.top+p and a.top>b.bottom-p
end
local labels={label("low",160,90,1),label("high",160,90,10),label("edge",15,170,5)}
local obstacles={{left=100,right=220,bottom=120,top=180},{left=140,right=180,bottom=75,top=105}}
local a=Layout.solve(labels,obstacles,bounds)
assert(a.visible==3 and a.hidden==0)
assert(a.by_id.high.slot=="below")
for i,p in ipairs(a.placements) do
    assert(p.id==labels[i].id and p.visible)
    local r=p.rect
    assert(r.left>=bounds.left and r.right<=bounds.right and r.bottom>=bounds.bottom and r.top<=bounds.top)
    assert(p.leader_x>=r.left and p.leader_x<=r.right and p.leader_y>=r.bottom and p.leader_y<=r.top)
    for _,o in ipairs(obstacles) do assert(not overlap(r,o,4)) end
    for j=1,i-1 do assert(not overlap(r,a.placements[j].rect,4)) end
end
local reverse=Layout.solve({labels[3],labels[2],labels[1]},obstacles,bounds)
for id,p in pairs(a.by_id) do assert(reverse.by_id[id].slot==p.slot) end
local stable=Layout.solve(labels,{},bounds,{previous=a.by_id})
assert(stable.by_id.high.slot=="below","stable previous slot was discarded")
local fallback=Layout.solve({labels[2]},{{left=100,right=220,bottom=0,top=80}},bounds,{previous=a.by_id})
assert(fallback.by_id.high.visible and fallback.by_id.high.slot=="above")
local budget=Layout.solve(labels,{},bounds,{max_visible=1})
assert(budget.visible==1 and budget.by_id.high.visible and budget.by_id.low.reason=="budget")
local hidden=Layout.solve({labels[1]},{bounds},bounds)
assert(hidden.hidden==1 and hidden.by_id.low.reason=="blocked")
local huge=label("huge",160,90,99);huge.width=400
assert(Layout.solve({huge},{},bounds).hidden==1)
assert(Layout.solve({}, {}, bounds).visible==0)
assert(not pcall(Layout.solve,{labels[1],labels[1]},{},bounds))
assert(not pcall(Layout.solve,{label("nan",0/0,0,1)},{},bounds))
-- Dense scene, multiple profiles, deterministic order and no collisions.
for _,w in ipairs({640,960,1280,1600}) do
    local b={left=12,right=w-12,bottom=20,top=340}
    local many={}
    for i=1,240 do
        many[i]={id=i,x=20+(i*73)%(w-40),y=25+(i*31)%300,
            width=35+i%35,height=14,priority=i%7,radius_x=5,radius_y=5}
    end
    local obstacles2={{left=0,right=w,bottom=0,top=55},{left=w-130,right=w,bottom=275,top=360}}
    local r=Layout.solve(many,obstacles2,b,{max_visible=96,padding=3})
    local repeat_result=Layout.solve(many,obstacles2,b,{max_visible=96,padding=3})
    assert(r.visible>0 and r.visible<=96 and r.visible+r.hidden==240)
    for i,p in ipairs(r.placements) do
        assert(p.visible==repeat_result.placements[i].visible and p.slot==repeat_result.placements[i].slot)
        if p.visible then
            for _,o in ipairs(obstacles2) do assert(not overlap(p.rect,o,3)) end
            for j=1,i-1 do
                local q=r.placements[j]
                if q.visible then assert(not overlap(p.rect,q.rect,3)) end
            end
        end
    end
end
print("PASS label layout: priority, obstacles, safe bounds, stable slots, budget and dense scenes")
