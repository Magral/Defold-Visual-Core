-- Deterministic tileable CPU height, color and tangent-space normal maps.
local M = {}
local palettes = {
    stone = {{35, 40, 48}, {123, 128, 132}, {209, 205, 190}},
    soil = {{47, 28, 15}, {119, 77, 41}, {193, 159, 97}},
    organic = {{19, 47, 39}, {56, 125, 86}, {171, 211, 121}},
    ice = {{21, 49, 79}, {88, 158, 194}, {220, 244, 250}},
}
local function finite(n)
    return type(n) == "number" and n == n and math.abs(n) < math.huge
end
local function integer(n, low, high)
    return finite(n) and n % 1 == 0 and n >= low and n <= high
end
local function clamp(n, low, high) return math.max(low, math.min(high, n)) end
local function lerp(a,b,t) return a+(b-a)*t end
local function smooth(t) return t*t*(3-2*t) end
local function hash(x,y,seed)
    -- Bounded integer arithmetic remains exact in Lua 5.1 doubles.
    local n = (x*374761 + y*668265 + seed*127412) % 65521
    n = (n*n + 8191*n + 131) % 65521
    return n / 65520
end
local function noise(u,v,cells,seed)
    local x,y = u*cells,v*cells
    local ix,iy = math.floor(x),math.floor(y)
    local a,b = smooth(x-ix),smooth(y-iy)
    return lerp(lerp(hash(ix%cells,iy%cells,seed),hash((ix+1)%cells,iy%cells,seed),a),
        lerp(hash(ix%cells,(iy+1)%cells,seed),hash((ix+1)%cells,(iy+1)%cells,seed),a),b)
end
function M.height(u,v,seed,cells,octaves)
    assert(finite(u) and finite(v), "invalid coordinates")
    assert(integer(seed,-2147483648,2147483647), "invalid seed")
    cells,octaves = cells or 4,octaves or 4
    assert(integer(cells,1,64) and integer(octaves,1,6), "invalid noise settings")
    u,v,seed = u%1,v%1,seed%65521
    local value,weight,total=0,1,0
    for i=1,octaves do
        value=value+noise(u,v,cells,(seed+i*7919)%65521)*weight
        total=total+weight
        weight,cells=weight*0.5,cells*2
    end
    return value/total
end
local function byte(n) return math.floor(clamp(n,0,255)+0.5) end
local function encode(n) return byte((n*0.5+0.5)*255) end
function M.generate(w,h,seed,options)
    assert(integer(w,2,512) and integer(h,2,512), "invalid texture dimensions")
    options=options or {}
    local palette=assert(palettes[options.style or "stone"], "unknown surface style")
    local strength=options.strength or 2
    assert(finite(strength) and strength>=0 and strength<=20, "invalid normal strength")
    local cells,octaves=options.cells or 4,options.octaves or 4
    local heights,colors,normals,gray={},{},{},{}
    for y=0,h-1 do
        for x=0,w-1 do
            heights[y*w+x+1]=M.height(x/w,y/h,seed,cells,octaves)
        end
    end
    local function at(x,y) return heights[(y%h)*w+(x%w)+1] end
    for y=0,h-1 do
        for x=0,w-1 do
            local i=y*w+x+1
            local z=heights[i]
            local segment=z<0.5 and 1 or 2
            local t=smooth(z*2-(segment-1))
            local a,b=palette[segment],palette[segment+1]
            colors[i]=string.char(byte(lerp(a[1],b[1],t)),byte(lerp(a[2],b[2],t)),byte(lerp(a[3],b[3],t)),255)
            -- Rows are stored top-to-bottom; tangent-space +Y points upward.
            local nx=-(at(x+1,y)-at(x-1,y))*strength*w/128
            local ny=(at(x,y+1)-at(x,y-1))*strength*h/128
            local length=math.sqrt(nx*nx+ny*ny+1)
            normals[i]=string.char(encode(nx/length),encode(ny/length),encode(1/length),255)
            local g=byte(z*255)
            gray[i]=string.char(g,g,g,255)
        end
    end
    return table.concat(colors),table.concat(normals),table.concat(gray)
end
return M
