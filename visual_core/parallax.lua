-- Layer displacement in world coordinates relative to a reference camera.
local M={}
local function finite(v) return type(v)=="number" and v==v and math.abs(v)<math.huge end
function M.offset(camera_x,camera_y,origin_x,origin_y,factor_x,factor_y)
    factor_y=factor_y==nil and factor_x or factor_y
    assert(finite(camera_x) and finite(camera_y) and finite(origin_x) and finite(origin_y)
        and finite(factor_x) and finite(factor_y),"invalid parallax parameters")
    return (camera_x-origin_x)*factor_x,(camera_y-origin_y)*factor_y
end
-- Stable positions of enough repeated tiles to cover the viewport.
-- origin is a tile CENTER, view_min/view_max are visible bounds.
function M.tiles(origin,tile_size,view_min,view_max,out)
    assert(finite(origin) and finite(tile_size) and tile_size>0 and finite(view_min)
        and finite(view_max) and view_max>=view_min,"invalid tile bounds")
    local first=math.floor((view_min-origin)/tile_size+0.5)
    local last=math.ceil((view_max-origin)/tile_size-0.5)
    if last<first then last=first end
    assert(last-first<4096,"too many parallax tiles")
    out=out or {}
    local count=0
    for i=first,last do count=count+1;out[count]=origin+i*tile_size end
    for i=#out,count+1,-1 do out[i]=nil end
    return out
end
return M
