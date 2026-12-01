
local light=require "visual_core.light_mask"
local radial=light.generate(32,32)
assert(#radial==32*32*4)
local alpha=function(data,x,y) return data:byte((y*32+x)*4+4) end
assert(alpha(radial,15,15)>alpha(radial,0,0))
assert(alpha(radial,15,15)>200,"radial mask must be brightest at its center")
assert(radial==light.generate(32,32))
local cone=light.generate(40,24,{kind="cone",direction=0,angle=math.pi/2,color={r=0.2,g=0.8,b=1}})
assert(#cone==40*24*4)
local function cone_alpha(x,y) return cone:byte((y*40+x)*4+4) end
assert(cone_alpha(29,12)>cone_alpha(9,12),"cone should point right")
local ring=light.generate(32,32,{kind="ring",ring_radius=0.6,thickness=0.2})
assert(#ring==32*32*4)
assert(alpha(ring,15,15)<alpha(ring,25,15),"ring should be transparent in its center")
assert(not pcall(light.generate,1,32))
assert(not pcall(light.generate,32,32,{kind="unknown"}))
assert(not pcall(light.generate,32,32,{radius=0}))
print("Light mask functional tests passed")
