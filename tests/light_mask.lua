local light=require "visual_core.light_mask"
local radial=light.generate(32,32)
assert(#radial==32*32*4)
local center=(16*32+16)*4+4
local edge=(0*32+0)*4+4
assert(radial:byte(center)>radial:byte(edge))
assert(radial==light.generate(32,32))
local cone=light.generate(40,24,{kind="cone",direction=0,angle=math.pi/2,color={r=0.2,g=0.8,b=1}})
assert(#cone==40*24*4)
local ring=light.generate(32,32,{kind="ring",ring_radius=0.6,thickness=0.2})
assert(#ring==32*32*4)
assert(not pcall(light.generate,1,32))
assert(not pcall(light.generate,32,32,{kind="unknown"}))
assert(not pcall(light.generate,32,32,{radius=0}))
print("Light mask functional tests passed")
