-- Deterministic shelf-packed RGBA atlas with optional edge extrusion.
local M={}
local function integer(v,lo,hi) return type(v)=="number" and v==v and v%1==0 and v>=lo and v<=hi end
local function clamp(v,lo,hi) return math.max(lo,math.min(hi,v)) end
function M.pack(frames,max_width,max_height,padding)
    assert(type(frames)=="table" and #frames>=1 and #frames<=64,"expected 1..64 frames")
    max_width,max_height=max_width or 512,max_height or 512
    padding=padding==nil and 1 or padding
    assert(integer(max_width,2,512) and integer(max_height,2,512),"invalid atlas bounds")
    assert(integer(padding,0,8),"invalid atlas padding")
    local items,ids={},{}
    for i,frame in ipairs(frames) do
        assert(type(frame)=="table","invalid frame "..i)
        local id=frame.id
        assert((type(id)=="string" and id~="") or (type(id)=="number" and id==id),"frame id required")
        local key=type(id)..":"..tostring(id)
        assert(not ids[key],"duplicate frame id")
        ids[key]=true
        assert(integer(frame.width,1,256) and integer(frame.height,1,256),"invalid frame dimensions")
        assert(type(frame.rgba)=="string" and #frame.rgba==frame.width*frame.height*4,"invalid frame RGBA")
        assert(frame.width+padding*2<=max_width and frame.height+padding*2<=max_height,"frame exceeds atlas bounds")
        items[#items+1]={id=id,key=key,width=frame.width,height=frame.height,rgba=frame.rgba}
    end
    table.sort(items,function(a,b)
        if a.height~=b.height then return a.height>b.height end
        if a.width~=b.width then return a.width>b.width end
        return a.key<b.key
    end)
    local x,y,row_height=padding,padding,0
    local used_width,used_height=0,0
    for _,item in ipairs(items) do
        if x+item.width+padding>max_width then
            x=padding
            y=y+row_height+padding*2
            row_height=0
        end
        assert(y+item.height+padding<=max_height,"atlas is full")
        item.x,item.y=x,y
        x=x+item.width+padding*2
        row_height=math.max(row_height,item.height)
        used_width=math.max(used_width,item.x+item.width+padding)
        used_height=math.max(used_height,item.y+item.height+padding)
    end
    local pixels={}
    local transparent=string.char(0,0,0,0)
    for i=1,used_width*used_height do pixels[i]=transparent end
    local placements={}
    for _,item in ipairs(items) do
        for py=-padding,item.height+padding-1 do
            local sy=clamp(py,0,item.height-1)
            for px=-padding,item.width+padding-1 do
                local sx=clamp(px,0,item.width-1)
                local dx,dy=item.x+px,item.y+py
                if dx>=0 and dx<used_width and dy>=0 and dy<used_height then
                    local source=(sy*item.width+sx)*4+1
                    pixels[dy*used_width+dx+1]=item.rgba:sub(source,source+3)
                end
            end
        end
        placements[item.id]={
            x=item.x,y=item.y,width=item.width,height=item.height,
            u0=item.x/used_width,v0=item.y/used_height,
            u1=(item.x+item.width)/used_width,v1=(item.y+item.height)/used_height,
        }
    end
    return table.concat(pixels),used_width,used_height,placements
end
return M
