local weather=require "visual_core.weather"
for _,kind in ipairs({"rain","snow","sandstorm","spores"}) do
    local a=weather.new(42,kind,48,600,400)
    local b=weather.new(42,kind,48,600,400)
    assert(a.count==48 and #a.particles==48)
    for i=1,a.count do
        local p,q=a.particles[i],b.particles[i]
        assert(p.x==q.x and p.y==q.y and p.vx==q.vx and p.vy==q.vy)
        assert(p.x>=-24 and p.x<=624 and p.y>=-24 and p.y<=424)
    end
    weather.update(a,0.1,35)
    weather.update(b,0.1,35)
    for i=1,a.count do
        local p,q=a.particles[i],b.particles[i]
        assert(p.x==q.x and p.y==q.y,"weather update must be deterministic")
    end
    assert(a.count==48)
end
local zero=weather.new(1,"snow",0,100,100)
weather.update(zero,0.25,0)
assert(zero.count==0)
assert(weather.visible_count(zero,1)==0)
assert(weather.visible_count(weather.new(2,"rain",16,100,100),0)==0)
assert(weather.visible_count(weather.new(2,"rain",16,100,100),0.5)==8)
assert(weather.visible_count(weather.new(2,"rain",16,100,100),1)==16)
assert(not pcall(weather.visible_count,zero,1.5))
assert(not pcall(weather.new,1,"hail",10,100,100))
assert(not pcall(weather.new,1,"rain",129,100,100))
assert(not pcall(weather.new,1,"rain",10,8,100))
assert(not pcall(weather.update,zero,2,0))
assert(not pcall(weather.update,zero,0.1,500))
print("Weather particle functional tests passed")
