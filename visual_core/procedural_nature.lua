-- Deterministic pixel-art flora and mineral sprites, returned as RGBA bytes.
local M = {}
local palettes = {
    forest = { leaf={ {20,62,43},{42,112,65},{91,164,88},{171,207,112} }, stem={72,48,31}, cap={192,83,63}, crystal={73,177,170} },
    desert = { leaf={ {71,82,35},{124,130,54},{180,166,77},{224,206,125} }, stem={112,75,43}, cap={177,103,54}, crystal={201,132,67} },
    ice = { leaf={ {36,89,113},{67,139,166},{125,194,205},{205,239,239} }, stem={72,103,126}, cap={126,196,218}, crystal={103,190,236} },
    alien = { leaf={ {53,42,103},{100,62,151},{173,83,171},{244,145,190} }, stem={70,46,99}, cap={205,91,157}, crystal={140,94,226} },
    ocean = { leaf={ {9,57,70},{18,105,117},{54,165,155},{166,229,199} }, stem={19,62,76}, cap={226,111,105}, crystal={75,185,219} },
}
local function finite(n) return type(n)=="number" and n==n and math.abs(n)<math.huge end
local function integer(n,lo,hi) return finite(n) and n%1==0 and n>=lo and n<=hi end
local function clamp(n) return math.max(0,math.min(255,math.floor(n+0.5))) end
local function hash(x,y,seed)
    local n=(x*374761+y*668265+seed*127412)%65521
    n=(n*n+8191*n+131)%65521
    return n/65520
end
local function mix(a,b,t) return a+(b-a)*t end
local function shade(c,t)
    return {clamp(c[1]*t),clamp(c[2]*t),clamp(c[3]*t),255}
end
function M.rasterize(kind,seed,width,height,options)
    assert(type(kind)=="string" and (kind=="tree" or kind=="fern" or kind=="mushroom" or kind=="crystal" or kind=="kelp" or kind=="coral" or kind=="random"),"unknown nature sprite")
    assert(integer(seed,-2147483648,2147483647),"invalid seed")
    assert(integer(width,16,256) and integer(height,16,256),"invalid sprite dimensions")
    options=options or {}
    local palette=assert(palettes[options.palette or "forest"],"unknown nature palette")
    local sx,sy=width/96,height/96
    local pixels={}
    local clear=string.char(0,0,0,0)
    for i=1,width*height do pixels[i]=clear end
    local function put(x,y,c)
        local px=math.floor(x*sx)+1
        local py=math.floor(y*sy)+1
        if px>=1 and px<=width and py>=1 and py<=height then
            pixels[(py-1)*width+px]=string.char(c[1],c[2],c[3],c[4] or 255)
        end
    end
    local function ellipse(cx,cy,rx,ry,c,angle)
        angle=angle or 0
        local ca,sa=math.cos(angle),math.sin(angle)
        for y=math.floor(cy-ry-1),math.ceil(cy+ry+1) do
            for x=math.floor(cx-rx-1),math.ceil(cx+rx+1) do
                local dx,dy=x+0.5-cx,y+0.5-cy
                local u=(dx*ca+dy*sa)/rx
                local v=(-dx*sa+dy*ca)/ry
                if u*u+v*v<=1 then put(x,y,c) end
            end
        end
    end
    local function line(x1,y1,x2,y2,r,c)
        local dx,dy=x2-x1,y2-y1
        local len2=dx*dx+dy*dy
        for y=math.floor(math.min(y1,y2)-r-1),math.ceil(math.max(y1,y2)+r+1) do
            for x=math.floor(math.min(x1,x2)-r-1),math.ceil(math.max(x1,x2)+r+1) do
                local t=len2==0 and 0 or math.max(0,math.min(1,((x+0.5-x1)*dx+(y+0.5-y1)*dy)/len2))
                local qx,qy=x1+t*dx,y1+t*dy
                if (x+0.5-qx)^2+(y+0.5-qy)^2<=r*r then put(x,y,c) end
            end
        end
    end
    local function polygon(points,c,light)
        local minx,maxx,miny,maxy=96,0,96,0
        for _,p in ipairs(points) do minx=math.min(minx,p[1]);maxx=math.max(maxx,p[1]);miny=math.min(miny,p[2]);maxy=math.max(maxy,p[2]) end
        for y=math.floor(miny),math.ceil(maxy) do
            for x=math.floor(minx),math.ceil(maxx) do
                local inside=false
                local j=#points
                for i=1,#points do
                    local a,b=points[i],points[j]
                    if ((a[2]>y+0.5)~=(b[2]>y+0.5)) and
                        (x+0.5<(b[1]-a[1])*(y+0.5-a[2])/(b[2]-a[2])+a[1]) then inside=not inside end
                    j=i
                end
                if inside then put(x,y,light and shade(c,light(x,y)) or c) end
            end
        end
    end
    local function leaf(index)
        return palette.leaf[math.max(1,math.min(4,index))]
    end
    local shift=(hash(seed,13,seed)-0.5)*8
    if kind=="random" then kind=({"tree","fern","mushroom","crystal","kelp","coral"})[seed%6+1] end
    if kind=="tree" then
        polygon({{43+shift,82},{51+shift,82},{54+shift,39},{46+shift,39}},palette.stem)
        line(49+shift,57,31+shift,39,2.4,shade(palette.stem,1.18))
        line(50+shift,55,67+shift,34,2.4,shade(palette.stem,1.18))
        local clusters={{35,34,18,17},{55,28,19,18},{45,18,17,15},{27,48,13,12},{64,47,14,12}}
        for i,v in ipairs(clusters) do
            local c=leaf((i+seed)%3+1)
            ellipse(v[1]+shift*0.35,v[2],v[3],v[4],shade(c,0.68))
            ellipse(v[1]+shift*0.35-2,v[2]-2,v[3]*0.88,v[4]*0.84,c)
            ellipse(v[1]+shift*0.35-5,v[2]-5,3.5,2.5,leaf(4))
        end
    elseif kind=="fern" then
        line(48,85,46+shift,17,2.1,shade(palette.stem,1.1))
        for i=1,7 do
            local t=i/8
            local y=78-t*58
            local x=48+shift*t
            local spread=8+14*t
            for side=-1,1,2 do
                local ex=x+side*spread
                local ey=y-5
                line(x,y,ex,ey,0.8,shade(palette.stem,1.1))
                ellipse(ex,ey,7,3.1,leaf((i+1)%3+1),side*0.5)
                ellipse(ex-side*1.1,ey-0.8,4,1.4,leaf(4),side*0.5)
            end
        end
        ellipse(47,82,5,4,leaf(2))
    elseif kind=="mushroom" then
        polygon({{39,80},{57,80},{54,43},{43,43}},shade(palette.stem,1.18))
        polygon({{47,76},{53,76},{51,46},{47,46}},shade(palette.stem,0.72))
        ellipse(48,39,29,18,shade(palette.cap,0.72))
        ellipse(48,34,27,17,palette.cap)
        ellipse(48,28,18,7,shade(palette.cap,1.22))
        for i=1,9 do
            local x=25+(hash(i,seed,19)*46)
            local y=29+hash(seed,i,31)*17
            if ((x-48)/27)^2+((y-34)/17)^2<0.82 then ellipse(x,y,1.7,1.2,leaf(4)) end
        end
        ellipse(51,55,3,10,shade(palette.stem,1.3))
    elseif kind=="kelp" then
        local stalk={}
        for i=0,8 do
            local t=i/8
            local x=48+shift*t+math.sin(t*2.7+seed*0.11)*4*t
            local y=88-t*75
            stalk[i+1]={x,y}
            if i>0 then
                local previous=stalk[i]
                line(previous[1],previous[2],x,y,math.max(0.9,2.1-t*0.9),shade(palette.stem,0.82+t*0.28))
            end
        end
        for i=2,7 do
            local t=i/8
            local x,y=stalk[i][1],stalk[i][2]
            for side=-1,1,2 do
                local ex=x+side*(8+10*t)
                local ey=y-5+(hash(i,side,seed)-0.5)*5
                local c=leaf((i+seed)%3+1)
                line(x,y,ex,ey,0.85,shade(palette.stem,1.1))
                ellipse(ex,ey,8+3*t,2.6,c,side*0.55)
                ellipse(ex-side*2,ey-0.8,4,1.1,leaf(4),side*0.55)
            end
        end
        ellipse(48,87,9,3,shade(palette.stem,0.7))
    elseif kind=="coral" then
        local function branch(x,y,angle,length,depth,index)
            local bend=(hash(depth,index,seed)-0.5)*0.28
            local a=angle+bend
            local ex=x+math.cos(a)*length
            local ey=y+math.sin(a)*length
            local c=depth==1 and palette.cap or leaf((depth+seed)%3+1)
            line(x,y,ex,ey,0.65+depth*0.38,c)
            ellipse(ex,ey,2.0+depth*0.35,2.0+depth*0.35,shade(c,1.18))
            if depth>1 then
                branch(ex,ey,a-0.58,length*0.72,depth-1,index*2+1)
                branch(ex,ey,a+0.58,length*0.72,depth-1,index*2+2)
            end
        end
        branch(48,89,-math.pi/2,23,4,1)
        branch(48,89,-math.pi/2-0.45,17,3,9)
        branch(48,89,-math.pi/2+0.45,17,3,17)
    elseif kind=="crystal" then
        local base=palette.crystal
        for i=1,5 do
            local cx=22+(i-1)*13+(hash(i,seed,3)-0.5)*5
            local height=28+hash(seed,i,7)*39
            local half=5+hash(i,seed,11)*3
            local top=84-height
            local pts={{cx-half,84},{cx-half*0.72,top+8},{cx,top},{cx+half*0.72,top+8},{cx+half,84}}
            polygon(pts,base,function(x) return x<cx and 0.72 or 1.16 end)
            polygon({{cx-half*0.72,top+8},{cx,top},{cx,84}},shade(base,1.28))
            line(cx,top,cx,84,0.7,shade(base,1.48))
            line(cx-half,84,cx-half*0.72,top+8,1,shade(base,0.65))
        end
        polygon({{15,85},{80,85},{74,91},{21,91}},shade(palette.stem,0.8))
    end
    -- Ground shadow anchors the sprite when placed on a biome tile.
    if kind~="crystal" then ellipse(48,86,24,4,shade(palette.stem,0.65)) end
    local out={}
    for i=1,#pixels do out[i]=pixels[i] end
    return table.concat(out),width,height
end
return M
