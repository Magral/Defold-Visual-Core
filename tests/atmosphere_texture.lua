local atmosphere=require "visual_core.atmosphere_texture"
for _,style in ipairs({"day","sunset","storm","alien","ice"}) do
    local a,w,h=atmosphere.generate(64,40,42,style)
    assert(w==64 and h==40 and #a==64*40*4)
    assert(a==select(1,atmosphere.generate(64,40,42,style)))
    local visible,transparent=false,false
    for i=4,#a,4 do
        local alpha=a:byte(i)
        if alpha>0 then visible=true else transparent=true end
    end
    assert(visible and transparent,"cloud field needs cloud and clear sky")
end
assert(atmosphere.generate(64,40,42,"day")~=atmosphere.generate(64,40,42,"storm"))
assert(atmosphere.generate(64,40,42,"day",0.5)~=atmosphere.generate(64,40,42,"day",1.5))
assert(not pcall(atmosphere.generate,64,40,42,"day",3))
assert(not pcall(atmosphere.generate,8,40,1))
assert(not pcall(atmosphere.generate,64,40,1,"unknown"))
print("Atmosphere texture functional tests passed")
