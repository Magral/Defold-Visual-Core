local field=require "visual_core.vegetation_field"
local options={count=72,margin=12,min_distance=9,cluster=0.55,
    scale_min=0.65,scale_max=1.4,kinds={"tree","fern","mushroom","crystal"}}
local a,count=field.generate(42,256,192,options)
local b,count_b=field.generate(42,256,192,options)
assert(count==72 and count_b==count and #a==count)
for i,p in ipairs(a) do
    local q=b[i]
    assert(p.id==i and p.x==q.x and p.y==q.y and p.kind==q.kind)
    assert(p.scale==q.scale and p.rotation==q.rotation and p.phase==q.phase and p.flip==q.flip)
    assert(p.x>=12 and p.x<=244 and p.y>=12 and p.y<=180)
    assert(p.scale>=0.65 and p.scale<=1.4)
    assert(p.rotation>=-180 and p.rotation<=180)
    assert(p.phase>=0 and p.phase<math.pi*2)
    for j=1,i-1 do
        local dx,dy=p.x-a[j].x,p.y-a[j].y
        assert(dx*dx+dy*dy>=81-1e-8,"minimum spacing was violated")
    end
end
local other=field.generate(43,256,192,options)
assert(a[1].x~=other[1].x or a[1].y~=other[1].y or a[1].kind~=other[1].kind)
local empty,n=field.generate(1,64,64,{count=0})
assert(n==0 and #empty==0)
local crowded,crowded_count=field.generate(1,64,64,{count=100,min_distance=30})
assert(crowded_count<=100 and crowded_count==#crowded)
local exact,exact_count=field.generate(1,64,64,{count=24,min_distance=0})
assert(exact_count==24)
assert(not pcall(field.generate,2147483648,64,64,{}))
assert(not pcall(field.generate,1,0,64,{}))
assert(not pcall(field.generate,1,64,64,{count=513}))
assert(not pcall(field.generate,1,64,64,{cluster=1.1}))
assert(not pcall(field.generate,1,64,64,{min_distance=-1}))
assert(not pcall(field.generate,1,64,64,{scale_min=2,scale_max=1}))
assert(not pcall(field.generate,1,64,64,{kinds={}}))
print("Vegetation field functional tests passed")
