local textures = require "visual_core.procedural_texture"
local cache = require "visual_core.texture_cache"
local outline = require "visual_core.procedural_outline"
local nature = require "visual_core.procedural_nature"
local vegetation_field = require "visual_core.vegetation_field"
local light_mask = require "visual_core.light_mask"
local shadow = require "visual_core.shadow"
local decals = require "visual_core.procedural_decal"
local volume = require "visual_core.volume_sprite"
local texture_atlas = require "visual_core.texture_atlas"
local palette_map = require "visual_core.palette_map"
local isometric = require "visual_core.isometric"
local atmosphere = require "visual_core.atmosphere_texture"
local surface_cache = cache.new(4, 4 * 128 * 128 * 8)

local M = {}

function M.render(mode, seed, strength)
    if mode == "surface_texture" or mode == "surface_normal" then
        local relief = math.floor(strength * 100 + 0.5) / 100
        local key = tostring(seed) .. ":" .. tostring(relief)
        local entry = surface_cache:get(key)
        if not entry then
            local color_pixels, normal_pixels = textures.generate(128, 128, seed, {
                style = ({ "stone", "soil", "organic", "ice" })[seed % 4 + 1],
                strength = relief * 5, cells = 5, octaves = 4,
            })
            entry = { color = color_pixels, normal = normal_pixels }
            surface_cache:put(key, entry, #color_pixels + #normal_pixels)
        end
        return mode == "surface_texture" and entry.color or entry.normal, 128, 128
    elseif mode == "outline" or mode == "glow" then
        local w, h = 64, 64
        local pixels = {}
        local shift = (seed % 5) - 2
        for y = 0, h - 1 do
            for x = 0, w - 1 do
                local body = ((x - 32) / 19)^2 + ((y - 39) / 23)^2 <= 1
                local head = ((x - 32) / 12)^2 + ((y - 16) / 12)^2 <= 1
                local left_horn = ((x - (22 + shift)) / 5)^2 + ((y - 8) / 9)^2 <= 1
                local right_horn = ((x - (42 + shift)) / 5)^2 + ((y - 8) / 9)^2 <= 1
                local tail = ((x - 50) / 8)^2 + ((y - 46) / 5)^2 <= 1
                local alpha = (body or head or left_horn or right_horn or tail) and 255 or 0
                pixels[#pixels + 1] = string.char(210, 224, 240, alpha)
            end
        end
        local source = table.concat(pixels)
        local edge, halo, out_w, out_h = outline.generate(w, h, source, {
            outline_width = 3, glow_radius = 20, padding = 20, glow_strength = strength,
            outline_color = { r = 0.20, g = 0.88, b = 1.0 },
            glow_color = { r = 0.08, g = 0.48, b = 1.0 },
        })
        return mode == "outline" and edge or halo, out_w, out_h
    elseif mode == "clouds" then
        local style=({"day","sunset","storm","alien","ice"})[seed%5+1]
        return atmosphere.generate(160,96,seed,style,0.35+strength*1.35)
    elseif mode == "vegetation_field" then
        local width,height=160,128
        local pixels={}
        local clear=string.char(0,0,0,0)
        for i=1,width*height do pixels[i]=clear end
        local placements=vegetation_field.generate(seed,width,height,{
            count=26,margin=22,min_distance=9,cluster=0.72,
            scale_min=0.72,scale_max=1.42,
            kinds={"tree","fern","mushroom","crystal","kelp","coral"},
        })
        table.sort(placements,function(a,b)
            if a.y~=b.y then return a.y<b.y end
            return a.x<b.x
        end)
        local function blit(source,sw,sh,ox,oy)
            for y=0,sh-1 do
                for x=0,sw-1 do
                    local source_index=(y*sw+x)*4+1
                    if source:byte(source_index+3)>0 then
                        local dx,dy=ox+x,oy+y
                        if dx>=0 and dx<width and dy>=0 and dy<height then
                            pixels[dy*width+dx+1]=source:sub(source_index,source_index+3)
                        end
                    end
                end
            end
        end
        for _,plant in ipairs(placements) do
            local palette=(plant.kind=="kelp" or plant.kind=="coral") and "ocean" or
                ({"forest","desert","ice","alien"})[(seed+plant.id)%4+1]
            local sw,sh=math.floor(24*plant.scale),math.floor(34*plant.scale)
            local sprite,w,h=nature.rasterize(plant.kind,seed+plant.id*17,sw,sh,{palette=palette})
            blit(sprite,w,h,math.floor(plant.x-w/2),math.floor(plant.y-h))
        end
        return table.concat(pixels),width,height
    elseif mode == "aquatic" then
        local kelp,kw,kh=nature.rasterize("kelp",seed,64,96,{palette="ocean"})
        local coral,cw,ch=nature.rasterize("coral",seed+1,64,96,{palette="ocean"})
        local width,height=128,96
        local pixels={}
        local clear=string.char(0,0,0,0)
        for i=1,width*height do pixels[i]=clear end
        local function blit(source,sw,sh,ox,oy)
            for y=0,sh-1 do
                for x=0,sw-1 do
                    local source_index=(y*sw+x)*4+1
                    local alpha=source:byte(source_index+3)
                    local dx,dy=ox+x,oy+y
                    if alpha>0 and dx>=0 and dx<width and dy>=0 and dy<height then
                        pixels[dy*width+dx+1]=source:sub(source_index,source_index+3)
                    end
                end
            end
        end
        blit(kelp,kw,kh,7,0)
        blit(coral,cw,ch,57,0)
        return table.concat(pixels),width,height
    elseif mode == "vegetation" then
        local palette=({"forest","desert","ice","alien"})[seed%4+1]
        return nature.rasterize("fern",seed,96,96,{palette=palette})
    elseif mode == "flora" or mode == "crystal" then
        local kind=mode=="crystal" and "crystal" or "random"
        local palette=({"forest","desert","ice","alien"})[seed%4+1]
        return nature.rasterize(kind,seed,96,96,{palette=palette})
    elseif mode == "light_mask" then
        local kind=({"radial","cone","ring"})[seed%3+1]
        return light_mask.generate(128,128,{kind=kind,direction=0.3,angle=math.pi*0.72,
            radius=0.48,ring_radius=0.68,thickness=0.18,
            color={r=0.28,g=0.78,b=1.0}}),128,128
    elseif mode == "shadow" then
        local width, height = 160, 128
        local pixels = {}
        for y = 0, height - 1 do
            for x = 0, width - 1 do
                local tone = (math.floor(x / 8) * 3 + math.floor(y / 8) * 5 + seed) % 9
                pixels[y * width + x + 1] = string.char(27 + tone, 52 + tone * 2, 38 + tone, 255)
            end
        end
        local function over_pixel(index, red, green, blue, alpha)
            local dr, dg, db, da = pixels[index]:byte(1, 4)
            local inverse = 1 - alpha / 255
            pixels[index] = string.char(
                math.min(255, math.floor(red + dr * inverse + 0.5)),
                math.min(255, math.floor(green + dg * inverse + 0.5)),
                math.min(255, math.floor(blue + db * inverse + 0.5)),
                math.min(255, math.floor(alpha + da * inverse + 0.5)))
        end
        local function composite(source)
            for index = 1, width * height do
                local offset = (index - 1) * 4 + 1
                local red, green, blue, alpha = source:byte(offset, offset + 3)
                if alpha > 0 then over_pixel(index, red, green, blue, alpha) end
            end
        end
        local function blit(source, sw, sh, ox, oy)
            for y = 0, sh - 1 do
                for x = 0, sw - 1 do
                    local source_index = (y * sw + x) * 4 + 1
                    local dx, dy = ox + x, oy + y
                    if dx >= 0 and dx < width and dy >= 0 and dy < height then
                        local red, green, blue, alpha = source:byte(source_index, source_index + 3)
                        if alpha > 0 then over_pixel(dy * width + dx + 1, red, green, blue, alpha) end
                    end
                end
            end
        end
        local dark = { r = 0.035, g = 0.045, b = 0.06 }
        composite(shadow.generate(width, height, {
            center_x = 0.46, center_y = 0.59, radius_x = 0.28, radius_y = 0.10,
            height = 0.55, light_angle = math.rad(-42), offset_scale = 0.18,
            spread = 0.65, softness = 0.38, opacity = 0.68, color = dark,
        }))
        composite(shadow.generate(width, height, {
            center_x = 0.76, center_y = 0.72, radius_x = 0.20, radius_y = 0.075,
            height = 0.82, light_angle = math.rad(-42), offset_scale = 0.18,
            spread = 0.6, softness = 0.42, opacity = 0.56, color = dark,
        }))
        local tree, tw, th = nature.rasterize("tree", seed, 44, 64, { palette = "forest" })
        local crystal, cw, ch = nature.rasterize("crystal", seed + 7, 36, 48, { palette = "ice" })
        blit(tree, tw, th, 52, 18)
        blit(crystal, cw, ch, 103, 44)
        return table.concat(pixels), width, height
    elseif mode == "texture_atlas" then
        local frames={}
        for _,kind in ipairs({"tree","fern","mushroom","crystal"}) do
            local pixels,w,h=nature.rasterize(kind,seed,36,36,{palette="forest"})
            frames[#frames+1]={id=kind,width=w,height=h,rgba=pixels}
        end
        for _,kind in ipairs({"kelp","coral"}) do
            local pixels,w,h=nature.rasterize(kind,seed,36,36,{palette="ocean"})
            frames[#frames+1]={id=kind,width=w,height=h,rgba=pixels}
        end
        local pixels,w,h=texture_atlas.pack(frames,128,96,2)
        return pixels,w,h

    elseif mode == "palette_swap" then
        local width, height = 64, 64
        local center = 32 + (seed % 5) - 2
        local radius = 18 + seed % 3
        local source_palette = {
            { r = 21, g = 31, b = 47 },
            { r = 54, g = 91, b = 111 },
            { r = 103, g = 170, b = 185 },
            { r = 201, g = 237, b = 226 },
        }
        local target_palettes = {
            {
                { r = 32, g = 22, b = 32 }, { r = 118, g = 44, b = 35 },
                { r = 217, g = 88, b = 44 }, { r = 255, g = 203, b = 104 },
            },
            {
                { r = 22, g = 39, b = 34 }, { r = 47, g = 91, b = 54 },
                { r = 103, g = 165, b = 76 }, { r = 213, g = 238, b = 141 },
            },
            {
                { r = 31, g = 25, b = 57 }, { r = 78, g = 59, b = 135 },
                { r = 149, g = 111, b = 214 }, { r = 224, g = 205, b = 255 },
            },
            {
                { r = 19, g = 40, b = 61 }, { r = 46, g = 99, b = 142 },
                { r = 98, g = 184, b = 212 }, { r = 218, g = 246, b = 255 },
            },
        }
        local function inside(x, y)
            if x < 0 or x >= width or y < 0 or y >= height then return false end
            local dx = (x - center) / radius
            local dy = (y - 40) / 18
            return dx * dx + dy * dy <= 1
        end
        local pixels = {}
        local transparent = string.char(0, 0, 0, 0)
        local function rgba(color)
            return string.char(color.r, color.g, color.b, 255)
        end
        for y = 0, height - 1 do
            for x = 0, width - 1 do
                local pixel = transparent
                if inside(x, y) then
                    local edge = not inside(x - 1, y) or not inside(x + 1, y)
                        or not inside(x, y - 1) or not inside(x, y + 1)
                    local color_index
                    if edge then
                        color_index = 1
                    elseif y >= 47 then
                        color_index = 2
                    elseif y <= 34 and x < center - 3 then
                        color_index = 4
                    else
                        color_index = 3
                    end
                    local left_eye = x >= center - 9 and x <= center - 7 and y >= 34 and y <= 38
                    local right_eye = x >= center + 6 and x <= center + 8 and y >= 34 and y <= 38
                    if left_eye or right_eye then
                        color_index = 1
                        if (x == center - 8 or x == center + 7) and y == 35 then
                            color_index = 4
                        end
                    end
                    pixel = rgba(source_palette[color_index])
                end
                pixels[y * width + x + 1] = pixel
            end
        end
        local source = table.concat(pixels)
        local variant = math.min(#target_palettes, math.floor(strength * #target_palettes) + 1)
        local remapped = palette_map.remap(source, width, height,
            source_palette, target_palettes[variant])
        return remapped, width, height
    elseif mode == "isometric_grid" then
        local width, height = 160, 128
        local tile_width, tile_height = 28, 16
        local origin_x, origin_y = 80, 100
        local palette_name = ({ "forest", "desert", "ice", "alien" })[seed % 4 + 1]
        local palettes = {
            forest = { top = { 66, 132, 82 }, edge = { 35, 78, 48 }, accent = { 126, 181, 104 } },
            desert = { top = { 173, 130, 77 }, edge = { 111, 76, 43 }, accent = { 225, 190, 126 } },
            ice = { top = { 87, 150, 185 }, edge = { 43, 91, 126 }, accent = { 174, 222, 241 } },
            alien = { top = { 107, 89, 160 }, edge = { 57, 45, 111 }, accent = { 184, 145, 221 } },
        }
        local colors = palettes[palette_name]
        local items = {}
        for tile_y = 0, 4 do
            for tile_x = 0, 4 do
                local elevation = ((seed + tile_x * 7 + tile_y * 11) % 4) * strength * 3.5
                items[#items + 1] = {
                    tile_x = tile_x, tile_y = tile_y, elevation = elevation,
                    order = (tile_x * 3 + tile_y) % 2,
                }
            end
        end
        local pixels = {}
        local transparent = string.char(0, 0, 0, 0)
        for i = 1, width * height do pixels[i] = transparent end
        local function put(x, y, color)
            if x >= 0 and x < width and y >= 0 and y < height then
                pixels[y * width + x + 1] = string.char(color[1], color[2], color[3], 255)
            end
        end
        local function blit(source, sw, sh, ox, oy)
            for py = 0, sh - 1 do
                for px = 0, sw - 1 do
                    local source_index = (py * sw + px) * 4 + 1
                    if source:byte(source_index + 3) > 0 then
                        local dx, dy = ox + px, oy + py
                        if dx >= 0 and dx < width and dy >= 0 and dy < height then
                            pixels[dy * width + dx + 1] = source:sub(source_index, source_index + 3)
                        end
                    end
                end
            end
        end
        for _, tile in ipairs(isometric.sort(items)) do
            local center_x, center_y = isometric.project(tile.tile_x, tile.tile_y,
                tile_width, tile_height, origin_x, origin_y, tile.elevation)
            local min_x = math.max(0, math.floor(center_x - tile_width * 0.5))
            local max_x = math.min(width - 1, math.ceil(center_x + tile_width * 0.5))
            local min_y = math.max(0, math.floor(height - center_y - tile_height * 0.5))
            local max_y = math.min(height - 1, math.ceil(height - center_y + tile_height * 0.5))
            for py = min_y, max_y do
                for px = min_x, max_x do
                    local screen_y = height - py - 0.5
                    if isometric.diamond_contains(px + 0.5, screen_y, center_x, center_y,
                        tile_width, tile_height) then
                        local edge = math.abs(px + 0.5 - center_x) / (tile_width * 0.5)
                            + math.abs(screen_y - center_y) / (tile_height * 0.5)
                        local color = edge > 0.82 and colors.edge or
                            (tile.elevation > 5 and colors.accent or colors.top)
                        put(px, py, color)
                    end
                end
            end
            if (tile.tile_x * 5 + tile.tile_y + seed) % 4 == 0 then
                local kind = (tile.tile_x + tile.tile_y) % 2 == 0 and "tree" or "crystal"
                local sprite, sw, sh = nature.rasterize(kind,
                    seed + tile.tile_x * 17 + tile.tile_y * 31, 16, 22, { palette = palette_name })
                blit(sprite, sw, sh, math.floor(center_x - sw * 0.5),
                    math.floor(height - center_y + tile_height * 0.5 - sh))
            end
        end
        return table.concat(pixels), width, height
    elseif mode == "volume_form" or mode == "volume_normal" or mode == "volume_sphere" then
        local forms={
            {x=59,y=62,rx=35,ry=30,angle=0.2},
            {x=89,y=51,rx=23,ry=19,angle=0.5},
            {kind="capsule",x1=45,y1=72,x2=25,y2=92,radius=9},
            {kind="capsule",x1=74,y1=75,x2=91,y2=100,radius=8},
            {x=59,y=60,rx=7,ry=5,cut=true},
        }
        local sphere=mode=="volume_sphere"
        if sphere then forms={{x=64,y=64,rx=54,ry=54}} end
        local color,w,h,normal=volume.generate(128,128,forms,{
            seed=seed, blend=10, bevel=sphere and 54 or 22,
            depth=10+strength*35, roughness=0.35,
            low_color=sphere and {0.12,0.19,0.34} or {0.035,0.14,0.18},
            high_color=sphere and {0.65,0.58,0.38} or {0.27,0.76,0.58},
            specular=0.45,rim_strength=0.40,
        })
        return mode=="volume_normal" and normal or color,w,h
    elseif mode == "decals" then
        local frames = {}
        local kinds = { "crack", "rune", "scorch", "moss", "puddle", "footprints" }
        local palettes = { "stone", "arcane", "soil", "forest", "ice", "organic" }
        for index, kind in ipairs(kinds) do
            local rgba, w, h = decals.rasterize(kind, seed + index * 17, 32, 32, {
                palette = palettes[index], detail = 3,
            })
            frames[#frames + 1] = { id = kind, width = w, height = h, rgba = rgba }
        end
        return texture_atlas.pack(frames, 128, 96, 2)
    end
    error("unknown raster effect " .. tostring(mode))
end

return M
