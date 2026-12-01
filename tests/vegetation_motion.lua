local vegetation=require "visual_core.vegetation_motion"
local x,a=vegetation.sway(1.25,0.8,1,0.4)
local x2,a2=vegetation.sway(1.25,0.8,1,0.4)
assert(x==x2 and a==a2)
assert(x~=vegetation.sway(2.25,0.8,1,0.4))
local calm,calm_angle=vegetation.sway(1.25,0,1,0.4)
assert(calm==0 and calm_angle==0)
local offsets,angles=vegetation.batch(2,1,{
    {amplitude=0.5,phase=0.1},{amplitude=1.2,phase=1.4,frequency=2.2},
})
assert(#offsets==2 and #angles==2 and offsets[1]~=offsets[2])
assert(not pcall(vegetation.sway,0,3,1,0))
assert(not pcall(vegetation.sway,0,1,3,0))
assert(not pcall(vegetation.batch,0,1,"invalid stems"))
print("Vegetation motion functional tests passed")
