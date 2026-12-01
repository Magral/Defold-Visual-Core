local tex=require "visual_core.procedural_texture"
local cache=require "visual_core.texture_cache"
for _,style in ipairs({"stone","soil","organic","ice"}) do
    local a,b,c=tex.generate(32,24,42,{style=style})
    assert(#a==32*24*4 and #b==#a and #c==#a)
    local d,e,g=tex.generate(32,24,42,{style=style})
    assert(a==d and b==e and c==g)
    assert(a~=tex.generate(32,24,43,{style=style}))
    for i=1,#b,4 do
        local r,g,z,alpha=b:byte(i,i+3)
        local x,y,n=r/127.5-1,g/127.5-1,z/127.5-1
        assert(math.abs(x*x+y*y+n*n-1)<0.025 and z>=128 and alpha==255)
    end
end
for _,u in ipairs({-0.25,0,0.125,0.9,1}) do
    assert(math.abs(tex.height(u,0.3,42)-tex.height(u+1,0.3,42))<1e-10)
    assert(math.abs(tex.height(u,0.3,42)-tex.height(u,1.3,42))<1e-10)
end
local _,flat=tex.generate(8,8,2,{strength=0})
assert(flat==string.rep(string.char(128,128,255,255),64))
assert(not pcall(tex.generate,0,1,2))
assert(not pcall(tex.generate,8,8,2,{style="unknown"}))
local c=cache.new(2,6)
assert(c:put("a","aaa",3) and c:put("b","bbb",3))
assert(c:get("a")=="aaa")
assert(c:put("c","ccc",3) and c:get("b")==nil and c:get("a")=="aaa")
assert(c:put("a","A",1) and c.bytes==4)
assert(not c:put("a","too large",7) and c:get("a")=="A")
assert(c:remove("c") and c.count==1 and c.bytes==1)
c:clear()
assert(c.count==0 and c.bytes==0 and c:get("a")==nil)
assert(not cache.new(0,5):put("x","x",1))
print("Procedural texture and cache functional tests passed")
