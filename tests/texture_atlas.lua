local atlas=require "visual_core.texture_atlas"
local red=string.rep(string.char(255,0,0,255),4)
local green=string.rep(string.char(0,255,0,255),3)
local blue=string.rep(string.char(0,0,255,255),3)
local frames={
    {id="b",width=2,height=2,rgba=red},
    {id="a",width=3,height=1,rgba=green},
    {id="c",width=1,height=3,rgba=blue},
}
local rgba,w,h,rects=atlas.pack(frames,10,10,1)
assert(#rgba==w*h*4 and rects.a and rects.b and rects.c)
local function pixel(x,y)
    local i=(y*w+x)*4+1
    return rgba:byte(i,i+3)
end
local b=rects.b
assert(pixel(b.x,b.y)==255)
assert(pixel(b.x-1,b.y)==255,"left padding must extrude edge pixels")
assert(pixel(b.x,b.y-1)==255,"top padding must extrude edge pixels")
assert(rects.b.u0==b.x/w and rects.b.v1==(b.y+b.height)/h)
local reversed={frames[3],frames[2],frames[1]}
local rgba2,w2,h2,rects2=atlas.pack(reversed,10,10,1)
assert(rgba==rgba2 and w==w2 and h==h2)
for _,id in ipairs({"a","b","c"}) do
    assert(rects[id].x==rects2[id].x and rects[id].y==rects2[id].y)
end
assert(not pcall(atlas.pack,{},16,16))
assert(not pcall(atlas.pack,{{id="x",width=2,height=2,rgba="bad"}},16,16))
assert(not pcall(atlas.pack,{{id="x",width=2,height=2,rgba=red},{id="x",width=2,height=2,rgba=red}},16,16))
assert(not pcall(atlas.pack,{{id="x",width=8,height=8,rgba=string.rep("x",256)}},8,8,1))
assert(not pcall(atlas.pack,{{id="x",width=8,height=8,rgba=string.rep("x",256)},{id="y",width=8,height=8,rgba=string.rep("x",256)}},10,10,1))
print("Texture atlas functional tests passed")
