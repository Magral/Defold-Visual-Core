-- Seeded soft cloud fields for sky backdrops; returns premultiplied RGBA bytes.
local M={}
local palettes={
    day={0.78,0.88,0.96},
    sunset={1.0,0.63,0.43},
    storm={0.42,0.49,0.59},
    alien={0.72,0.48,0.82},
    ice={0.62,0.82,0.91},
}
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<math.huge end
local function integer(v,lo,hi) return finite(v) and v%1==0 and v>=lo and v<=hi end
local function clamp(v) return math.max(0,math.min(1,v)) end
local function smooth(a,b,x)
    local t=clamp((x-a)/(b-a))
    return t*t*(3-2*t)
end
local function random(state)
    state.seed=state.seed*48271%2147483647
    return state.seed/2147483647
end
function M.generate(width,height,seed,style,density_scale)
    density_scale=density_scale or 1
    assert(finite(density_scale) and density_scale>=0 and density_scale<=2,"cloud density must be 0..2")
    assert(integer(width,16,256) and integer(height,16,256),"cloud texture dimensions must be 16..256")
    assert(integer(seed,-2147483648,2147483647),"invalid cloud seed")
    style=style or "day"
    local color=assert(palettes[style],"unknown cloud palette")
    local state={seed=math.floor(seed)%(2147483647-1)+1}
    local clouds={}
    for i=1,22 do
        clouds[i]={
            x=random(state)*width,y=height*(0.16+random(state)*0.64),
            rx=width*(0.035+random(state)*0.105),ry=height*(0.055+random(state)*0.17),
            density=(0.45+random(state)*0.65)*density_scale,
        }
    end
    local pixels={}
    for y=0,height-1 do
        for x=0,width-1 do
            local density=0
            for i=1,#clouds do
                local c=clouds[i]
                local dx=math.abs((x+0.5)-c.x)
                dx=math.min(dx,width-dx)
                local dy=(y+0.5)-c.y
                local d=(dx/c.rx)^2+(dy/c.ry)^2
                density=density+c.density*math.exp(-d*1.65)
            end
            local alpha=smooth(0.42,1.18,density)*0.88
            local wisps=0.035*math.max(0,math.sin(x*0.095+y*0.037+seed*0.13))
            alpha=clamp(alpha+wisps)
            local a=math.floor(alpha*255+0.5)
            pixels[#pixels+1]=string.char(
                math.floor(color[1]*a+0.5),math.floor(color[2]*a+0.5),
                math.floor(color[3]*a+0.5),a)
        end
    end
    return table.concat(pixels),width,height
end
return M
