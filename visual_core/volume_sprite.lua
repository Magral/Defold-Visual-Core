-- Smooth union of ellipses and capsules with optional cutouts and procedural relief.
local M={}
local Relief=require "visual_core.relief"
local Texture=require "visual_core.procedural_texture"
local sqrt,min,max,abs=math.sqrt,math.min,math.max,math.abs
local function finite(n) return type(n)=="number" and n==n and abs(n)<math.huge end
local function param(n,d,lo,hi)
    if n==nil then n=d end
    assert(finite(n) and n>=lo and n<=hi,"invalid volume parameter")
    return n
end
local function clamp(n) return max(0,min(1,n)) end
local function smoothmin(a,b,k)
    if k==0 then return min(a,b) end
    local t=clamp(0.5+0.5*(b-a)/k)
    return b+(a-b)*t-k*t*(1-t)
end
local function compile(s)
    local kind=s.kind or "ellipse"
    if kind=="ellipse" then
        local x,y=param(s.x,0,-4096,4096),param(s.y,0,-4096,4096)
        local rx=param(s.rx,16,0.5,1024)
        local ry=param(s.ry,rx,0.5,1024)
        local angle=param(s.angle,0,-100,100)
        local ca,sa=math.cos(angle),math.sin(angle)
        return function(px,py)
            local dx,dy=px-x,py-y
            local u,v=(dx*ca+dy*sa)/rx,(-dx*sa+dy*ca)/ry
            return (sqrt(u*u+v*v)-1)*min(rx,ry)
        end
    elseif kind=="capsule" then
        local x1,y1=param(s.x1,0,-4096,4096),param(s.y1,0,-4096,4096)
        local x2,y2=param(s.x2,0,-4096,4096),param(s.y2,0,-4096,4096)
        local r=param(s.radius,8,0.5,1024)
        local dx,dy=x2-x1,y2-y1
        local len2=dx*dx+dy*dy
        return function(px,py)
            local t=len2>0 and clamp(((px-x1)*dx+(py-y1)*dy)/len2) or 0
            local ux,uy=px-x1-t*dx,py-y1-t*dy
            return sqrt(ux*ux+uy*uy)-r
        end
    end
    error("unknown volume shape")
end
function M.field(w,h,shapes,o)
    assert(finite(w) and w%1==0 and w>=2 and w<=512 and finite(h) and h%1==0 and h>=2 and h<=512,"invalid dimensions")
    assert(type(shapes)=="table" and #shapes>=1 and #shapes<=32,"expected 1..32 shapes")
    o=o or {}
    local blend=param(o.blend,5,0,128)
    local bevel=param(o.bevel,16,0.5,1024)
    local depth=param(o.depth,24,0,512)
    local roughness=param(o.roughness,0,0,1)
    local seed=param(o.seed,0,-2147483648,2147483647)
    local cells=param(o.cells,6,1,64)
    assert(seed%1==0 and cells%1==0,"seed and cells must be integers")
    local add,cut={},{}
    for i=1,#shapes do
        assert(type(shapes[i])=="table","invalid shape")
        local dest=shapes[i].cut and cut or add
        dest[#dest+1]=compile(shapes[i])
    end
    assert(#add>0,"at least one additive shape required")
    local heights,coverage={},{}
    for y=0,h-1 do
        for x=0,w-1 do
            local px,py=x+0.5,y+0.5
            local d=add[1](px,py)
            for i=2,#add do d=smoothmin(d,add[i](px,py),blend) end
            for i=1,#cut do d=max(d,-cut[i](px,py)) end
            local a=clamp(0.5-d)
            local t=clamp(-d/bevel)
            local z=depth*sqrt(t*(2-t))
            if a>0 and roughness>0 then
                local n=Texture.height(px/w,py/h,seed,cells,3)
                z=max(0,z+(n-0.5)*depth*roughness*t)
            end
            local i=y*w+x+1
            coverage[i]=a; heights[i]=z
        end
    end
    return heights,coverage
end
function M.generate(w,h,shapes,o)
    o=o or {}
    local heights,coverage=M.field(w,h,shapes,o)
    local settings={}
    for k,v in pairs(o) do settings[k]=v end
    settings.coverage=coverage
    settings.height_scale=o.height_scale or max(1,o.depth or 24)
    local color,normal,height=Relief.render(w,h,heights,settings)
    return color,w,h,normal,height
end
return M
