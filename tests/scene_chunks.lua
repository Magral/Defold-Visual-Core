local chunks=require "visual_core.scene_chunks"
local records={
    {id=9,x=12,y=2,kind="tree"},
    {id=3,x=5,y=5,kind="rock"},
    {id=7,x=-1,y=4,kind="fern"},
    {id=2,x=11,y=11,kind="tree"},
}
local scene=chunks.build(records,10,8)
assert(scene.count==4 and #scene.ordered==4)
assert(scene.ordered[1].x==-1 and scene.ordered[1].y==0)
assert(scene.ordered[2].x==0 and scene.ordered[2].y==0)
assert(scene.ordered[2].items[1].id==3 and scene.ordered[3].items[1].id==9)
local visible,count=chunks.visible(scene,0,0,9,9)
assert(count==1 and visible[1]==scene.ordered[2])
local reuse={false,false}
local same,n=chunks.visible(scene,-2,0,10,10,reuse)
assert(same==reuse and n==4 and #reuse==4)
assert(reuse[1].x==-1 and reuse[2].x==0 and reuse[3].x==1 and reuse[4].y==1)
local empty,en=chunks.visible(chunks.build({},16),0,0,1,1)
assert(en==0 and #empty==0)
assert(chunks.select_lod(20,{50,100},250)==1)
assert(chunks.select_lod(50,{50,100},250)==1)
assert(chunks.select_lod(75,{50,100},250)==2)
assert(chunks.select_lod(120,{50,100},250)==3)
assert(chunks.select_lod(250,{50,100},250)=="impostor")
assert(chunks.select_lod(0,{50,100})==1)
assert(not pcall(chunks.build,{{id=1,x=0,y=0},{id=1,x=1,y=1}},10))
assert(not pcall(chunks.build,{{id=1,x=0,y=0}},10,0))
assert(not pcall(chunks.build,{{id=1,x=0/0,y=0}},10))
assert(not pcall(chunks.visible,scene,4,0,1,2))
assert(not pcall(chunks.select_lod,1,{50,50}))
assert(not pcall(chunks.select_lod,1,{50},40))
print("Visual scene chunk functional tests passed")
