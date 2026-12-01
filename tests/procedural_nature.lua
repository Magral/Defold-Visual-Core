local nature=require "visual_core.procedural_nature"
for _,kind in ipairs({"tree","fern","mushroom","crystal","random"}) do
    local a,w,h=nature.rasterize(kind,42,64,80)
    assert(w==64 and h==80 and #a==64*80*4)
    assert(a==select(1,nature.rasterize(kind,42,64,80)))
    assert(a~=select(1,nature.rasterize(kind,43,64,80)))
    local visible=false
    for i=4,#a,4 do if a:byte(i)>0 then visible=true;break end end
    assert(visible,kind.." sprite is empty")
end
local forest=nature.rasterize("tree",42,64,80,{palette="forest"})
local ice=nature.rasterize("tree",42,64,80,{palette="ice"})
assert(forest~=ice,"biome palettes should visibly differ")
assert(not pcall(nature.rasterize,"unknown",1,32,32))
assert(not pcall(nature.rasterize,"tree",1,8,32))
assert(not pcall(nature.rasterize,"tree",1,32,32,{palette="unknown"}))
print("Procedural nature functional tests passed")
