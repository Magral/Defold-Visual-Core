local planet = require "visual_core.planet_map"
local identity = require "visual_core.procedural_identity"
local portrait = require "visual_core.species_portrait"
local settlement = require "visual_core.settlement_art"
local textures = require "visual_core.procedural_texture"
local cache = require "visual_core.texture_cache"
local outline = require "visual_core.procedural_outline"
local nature = require "visual_core.procedural_nature"
local vegetation_field = require "visual_core.vegetation_field"
local light_mask = require "visual_core.light_mask"
local texture_atlas = require "visual_core.texture_atlas"
local atmosphere = require "visual_core.atmosphere_texture"
local surface_cache = cache.new(4, 4 * 128 * 128 * 8)

local M = {}
local forest = { id = 1, biome = "forest", elevation = 0.65, temperature = 0.59 }
local ocean = { id = 2, biome = "ocean" }
local color = { r = 0.18, g = 0.54, b = 0.42 }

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
    elseif mode == "planet" then
        return planet.rasterize({ forest, ocean, ocean, forest }, { color, color, color, color },
            seed, 192, 128, { r = 0.09, g = 0.22, b = 0.38 }, strength >= 0.5,
            { columns = 2, rows = 2 }), 192, 128
    elseif mode == "space" then
        return planet.space(seed), planet.SPACE_WIDTH, planet.SPACE_HEIGHT
    elseif mode == "landscape" or mode == "settlement" then
        local pixels = planet.landscape(forest, color, seed)
        if mode == "settlement" then
            local art = settlement.rasterize(seed, forest, math.floor(strength * 4),
                { x = 0.86, y = 0.59, z = 0.32 }, 5)
            pixels = settlement.in_landscape(pixels, planet.REGION_WIDTH, planet.REGION_HEIGHT, art, false)
        end
        return pixels, planet.REGION_WIDTH, planet.REGION_HEIGHT
    elseif mode == "portrait" then
        return portrait.rasterize({ id = 1, role = "predator", traits = { defense = strength } }, seed),
            portrait.SIZE, portrait.SIZE
    elseif mode == "palette" then
        local palette = identity.palette(seed, { temperature = strength, moisture = 0.65, ocean_share = 0.4 })
        local keys = {}
        for key in pairs(palette.biome_colors) do keys[#keys + 1] = key end
        table.sort(keys)
        local row = {}
        for _, key in ipairs(keys) do
            local c = palette.biome_colors[key]
            row[#row + 1] = string.rep(string.char(math.floor(c.r * 255), math.floor(c.g * 255),
                math.floor(c.b * 255), 255), 16)
        end
        return string.rep(table.concat(row), 32), #keys * 16, 32
    end
    error("unknown raster effect " .. tostring(mode))
end

return M
