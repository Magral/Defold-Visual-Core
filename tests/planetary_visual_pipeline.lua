local surface=require "visual_core.procedural_texture"
local atmosphere=require "visual_core.atmosphere_texture"
local nature=require "visual_core.procedural_nature"
local field=require "visual_core.vegetation_field"
local volume=require "visual_core.volume_sprite"
local relief=require "visual_core.relief"

local color,normal,height=surface.generate(32,16,418,{style="organic",cells=3,octaves=3})
assert(#color==32*16*4 and #normal==#color and #height==#color)
assert(color==select(1,surface.generate(32,16,418,{style="organic",cells=3,octaves=3})))
local clouds,w,h=atmosphere.generate(32,16,419,"storm",0.8)
assert(w==32 and h==16 and #clouds==32*16*4)
assert(clouds==select(1,atmosphere.generate(32,16,419,"storm",0.8)))
local plants,count=field.generate(420,128,96,{count=8,min_distance=6,kinds={"fern","crystal"}})
assert(count==#plants and count>0 and count<=8)
local sprite,sw,sh=nature.rasterize(plants[1].kind,420+plants[1].id,24,24,{palette="forest"})
assert(sw==24 and sh==24 and #sprite==sw*sh*4)
local heights,coverage=volume.field(16,16,{{x=8,y=8,rx=6,ry=5}},{depth=8})
local lit,lit_normal,lit_height=relief.render(16,16,heights,{coverage=coverage})
assert(#lit==16*16*4 and #lit_normal==#lit and #lit_height==#lit)
print("Planetary visual pipeline functional tests passed")
