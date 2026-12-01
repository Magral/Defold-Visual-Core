local camera=require "visual_core.camera_fx"
local parallax=require "visual_core.parallax"
local function near(a,b) assert(math.abs(a-b)<1e-8,tostring(a).." ~= "..tostring(b)) end
local a,b=camera.new(),camera.new()
for _,s in ipairs({a,b}) do camera.target(s,100,-30,2);camera.shake(s,12,0.4,17,42);camera.punch(s,0.2,0.3) end
local x,y,z=camera.step(a,0.2)
camera.step(b,0.1)
local bx,by,bz=camera.step(b,0.1)
near(x,bx);near(y,by);near(z,bz)
assert(a.x>0 and a.x<100 and a.zoom>1 and z>a.zoom)
local _,_,_,sx,sy=camera.step(a,0.3)
near(sx,0);near(sy,0);near(a.punch_left,0)
local px,py=parallax.offset(100,50,20,10,0.2,0.5)
near(px,16);near(py,20)
local tiles=parallax.tiles(10,40,-100,100)
assert(tiles[1]-20<=-100 and tiles[#tiles]+20>=100)
for i=2,#tiles do near(tiles[i]-tiles[i-1],40) end
local same=parallax.tiles(0,40,-1,1,tiles)
assert(same==tiles and #same==1 and same[1]==0)
assert(not pcall(camera.step,a,-1))
assert(not pcall(parallax.tiles,0,0,0,100))
print("Camera and parallax functional tests passed")
