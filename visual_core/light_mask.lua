-- CPU-generated premultiplied RGBA masks for radial lights, cones and rings.
local M={}
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<math.huge end
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
local function smooth(a,b,x)
    local t=clamp((x-a)/(b-a),0,1)
    return t*t*(3-2*t)
end
function M.generate(width,height,options)
    assert(finite(width) and width%1==0 and width>=2 and width<=512,"invalid mask width")
    assert(finite(height) and height%1==0 and height>=2 and height<=512,"invalid mask height")
    options=options or {}
    local kind=options.kind or "radial"
    assert(kind=="radial" or kind=="cone" or kind=="ring","unknown light mask")
    local cx=options.center_x==nil and 0.5 or options.center_x
    local cy=options.center_y==nil and 0.5 or options.center_y
    local radius=options.radius==nil and 0.48 or options.radius
    local inner=options.inner_radius or 0
    local falloff=options.falloff or 1.6
    local direction=options.direction or 0
    local angle=options.angle or math.pi/3
    local softness=options.softness or 0.12
    local color=options.color or {r=1,g=1,b=1}
    for _,v in ipairs({cx,cy,radius,inner,falloff,direction,angle,softness,color.r,color.g,color.b}) do
        assert(finite(v),"invalid light mask parameter")
    end
    assert(cx>=0 and cx<=1 and cy>=0 and cy<=1 and radius>0 and radius<=1 and inner>=0 and inner<radius,"invalid light bounds")
    assert(falloff>0 and angle>0 and angle<=math.pi*2 and softness>0 and softness<=1,"invalid light falloff")
    assert(color.r>=0 and color.r<=1 and color.g>=0 and color.g<=1 and color.b>=0 and color.b<=1,"invalid light color")
    local out={}
    for y=0,height-1 do
        for x=0,width-1 do
            local dx=(x+0.5)/width-cx
            local dy=(y+0.5)/height-cy
            local aspect=width/height
            dx=dx*aspect
            local distance=math.sqrt(dx*dx+dy*dy)
            local edge=1-smooth(radius-softness*radius,radius,distance)
            local center=smooth(inner*radius,math.max(inner*radius+0.0001,inner*radius+softness*radius),distance)
            local alpha
            if kind=="ring" then
                local ring_radius=options.ring_radius or 0.62
                local thickness=options.thickness or 0.08
                assert(finite(ring_radius) and finite(thickness) and ring_radius>0 and ring_radius<=1 and thickness>0 and thickness<1,"invalid ring")
                alpha=(1-smooth(thickness*0.5,thickness,distance-math.abs(ring_radius*radius-distance)))*edge
            else
                alpha=edge*center*math.pow(clamp(1-distance/radius,0,1),falloff)
                if kind=="cone" and distance>0.00001 then
                    local dot=(dx*math.cos(direction)+dy*math.sin(direction))/distance
                    local cutoff=math.cos(angle*0.5)
                    alpha=alpha*(1-smooth(cutoff-softness,cutoff+softness,dot))
                end
            end
            alpha=clamp(alpha,0,1)
            out[#out+1]=string.char(
                math.floor(color.r*alpha*255+0.5),
                math.floor(color.g*alpha*255+0.5),
                math.floor(color.b*alpha*255+0.5),
                math.floor(alpha*255+0.5))
        end
    end
    return table.concat(out)
end
return M
