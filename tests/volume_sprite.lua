local Volume=require "visual_core.volume_sprite"
local Relief=require "visual_core.relief"
local function pixel(s,w,x,y) return s:byte((y*w+x)*4+1,(y*w+x)*4+4) end
local w,h=48,48
local shapes={{x=24,y=24,rx=18,ry=15},{kind="capsule",x1=24,y1=24,x2=41,y2=25,radius=4}}
local opts={depth=16,bevel=14,blend=5,roughness=0.25,seed=12}
local a,aw,ah,n,z=Volume.generate(w,h,shapes,opts)
assert(aw==w and ah==h and #a==w*h*4 and #n==#a and #z==#a)
assert(a==Volume.generate(w,h,shapes,opts))
local r,g,b,alpha=pixel(a,w,0,0); assert(r==0 and g==0 and b==0 and alpha==0)
local _,_,_,center_alpha=pixel(a,w,24,24); assert(center_alpha==255)
for i=1,#a,4 do local rr,gg,bb,aa=a:byte(i,i+3);assert(rr<=aa and gg<=aa and bb<=aa) end
assert(a~=Volume.generate(w,h,shapes,{depth=16,bevel=14,blend=5,roughness=0.25,seed=13}))
local hole=Volume.generate(w,h,{{x=24,y=24,rx=18},{x=24,y=24,rx=5,cut=true}},{})
local _,_,_,ha=pixel(hole,w,24,24);assert(ha==0)
local _,_,_,ha2=pixel(hole,w,24,33);assert(ha2==255)
local heights,mask=Volume.field(32,32,{{x=16,y=16,rx=12,ry=8}},{depth=10,bevel=8})
assert(#heights==1024 and #mask==1024 and heights[16*32+16+1]>9)
local partial=false
for _,v in ipairs(mask) do if v>0 and v<1 then partial=true end end
assert(partial)
local flat={0,0,0,0,0,0,0,0,0}
local c,nn=Relief.render(3,3,flat,{ambient=1,specular=0,rim_strength=0,albedo_rgb=string.rep(string.char(100,50,20),9)})
local fr,fg,fb,fa=pixel(c,3,1,1); assert(fr==100 and fg==50 and fb==20 and fa==255)
local nr,ng,nb,na=pixel(nn,3,1,1);assert(nr==128 and ng==128 and nb==255 and na==255)
local _,ramp_n=Relief.render(3,3,{0,1,2,0,1,2,0,1,2},{})
local rx,ry,rz=pixel(ramp_n,3,1,1);assert(rx<128 and ry==128 and rz>128 and rz<255)
assert(Volume.generate(w,h,shapes,{light_x=-1,light_y=0})~=Volume.generate(w,h,shapes,{light_x=1,light_y=0}))
assert(not pcall(Volume.field,0,h,shapes,{}))
assert(not pcall(Volume.field,w,h,{{kind="unknown"}},{}))
assert(not pcall(Volume.field,w,h,{{x=10,y=10,rx=3,cut=true}},{}))
assert(not pcall(Relief.render,3,3,{0},{}))
assert(not pcall(Relief.render,3,3,flat,{coverage={1}}))
print("PASS volume sprite and relief")
