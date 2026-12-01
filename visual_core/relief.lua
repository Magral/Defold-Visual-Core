-- Arbitrary height field lighting. Heights are in pixels, rows top-to-bottom.
local M={}
local min,max,sqrt,floor=math.min,math.max,math.sqrt,math.floor
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<math.huge end
local function number(n,d,lo,hi)
    if n==nil then n=d end
    assert(finite(n) and n>=lo and n<=hi,"invalid relief parameter")
    return n
end
local function clamp(n) return max(0,min(1,n)) end
local function byte(n) return floor(clamp(n)*255+0.5) end
local function rgb(c,d)
    c=c or d
    assert(type(c)=="table","expected RGB array")
    for i=1,3 do assert(finite(c[i]) and c[i]>=0 and c[i]<=1,"invalid RGB channel") end
    return c
end
local function unit(x,y,z)
    local l=sqrt(x*x+y*y+z*z)
    return x/l,y/l,z/l
end
function M.render(w,h,heights,o)
    assert(finite(w) and w%1==0 and w>=2 and w<=512 and finite(h) and h%1==0 and h>=2 and h<=512,"invalid dimensions")
    assert(type(heights)=="table" and #heights==w*h,"height field size mismatch")
    o=o or {}
    local mask,albedo=o.coverage,o.albedo_rgb
    assert(mask==nil or (type(mask)=="table" and #mask==w*h),"coverage size mismatch")
    assert(albedo==nil or (type(albedo)=="string" and #albedo==w*h*3),"albedo size mismatch")
    local low=rgb(o.low_color,{0.10,0.27,0.28})
    local high=rgb(o.high_color,{0.55,0.86,0.65})
    local rim=rgb(o.rim_color,{0.38,0.85,0.95})
    local scale=number(o.height_scale,32,0.001,4096)
    local strength=number(o.strength,1,0,20)
    local ambient=number(o.ambient,0.25,0,1)
    local specular=number(o.specular,0.25,0,1)
    local gloss=number(o.gloss,24,1,128)
    local rim_strength=number(o.rim_strength,0.18,0,1)
    local opacity=number(o.opacity,1,0,1)
    local lx,ly,lz=unit(number(o.light_x,-0.6,-1,1),number(o.light_y,0.7,-1,1),number(o.light_z,0.75,0.001,1))
    local hx,hy,hz=unit(lx,ly,lz+1)
    for i=1,w*h do
        assert(finite(heights[i]) and math.abs(heights[i])<=4096,"invalid height sample")
        if mask then assert(finite(mask[i]) and mask[i]>=0 and mask[i]<=1,"invalid coverage") end
    end
    local function at(x,y)
        if o.wrap then x,y=x%w,y%h
        else x,y=max(0,min(w-1,x)),max(0,min(h-1,y)) end
        return heights[y*w+x+1]
    end
    local color,normal,gray={},{},{}
    for y=0,h-1 do
        for x=0,w-1 do
            local i=y*w+x+1
            local cov=mask and mask[i] or 1
            local a=cov*opacity
            local nx,ny,nz=0,0,1
            if cov>0 then
                nx,ny,nz=unit(-(at(x+1,y)-at(x-1,y))*0.5*strength,
                    (at(x,y+1)-at(x,y-1))*0.5*strength,1)
            end
            local lit=ambient+(1-ambient)*max(0,nx*lx+ny*ly+nz*lz)
            local shine=specular*max(0,nx*hx+ny*hy+nz*hz)^gloss
            local edge=rim_strength*(1-nz)^2
            local t=clamp(heights[i]/scale)
            local r,g,b
            if albedo then r,g,b=albedo:byte((i-1)*3+1,i*3);r,g,b=r/255,g/255,b/255
            else r,g,b=low[1]+(high[1]-low[1])*t,low[2]+(high[2]-low[2])*t,low[3]+(high[3]-low[3])*t end
            color[i]=string.char(byte(clamp(r*lit+shine+rim[1]*edge)*a),
                byte(clamp(g*lit+shine+rim[2]*edge)*a),
                byte(clamp(b*lit+shine+rim[3]*edge)*a),byte(a))
            normal[i]=string.char(byte(nx*0.5+0.5),byte(ny*0.5+0.5),byte(nz*0.5+0.5),255)
            local v=byte(t*cov)
            gray[i]=string.char(v,v,v,255)
        end
    end
    return table.concat(color),table.concat(normal),table.concat(gray)
end
return M
