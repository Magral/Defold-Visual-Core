local map = require 'visual_core.planet_map'
local identity = require 'visual_core.procedural_identity'
local portrait = require 'visual_core.species_portrait'
local settlement = require 'visual_core.settlement_art'

local region = { id = 1, biome = 'grassland', elevation = .5, temperature = .5, moisture = .5 }
local climate = { temperature = .5, moisture = .5, ocean_share = .2 }
local palette = identity.palette(42, climate)
local same = identity.palette(42, climate)
assert(palette.biome_colors.grassland.r == same.biome_colors.grassland.r)
local color = palette.biome_colors.grassland
local globe = map.rasterize({region}, {color}, 42, 32, 16, palette.biome_colors.ocean, true, {columns = 1, rows = 1})
assert(#globe == 32 * 16 * 4)
assert(globe == map.rasterize({region}, {color}, 42, 32, 16, palette.biome_colors.ocean, true, {columns = 1, rows = 1}))
local landscape = map.landscape(region, color, 42)
assert(#landscape == map.REGION_WIDTH * map.REGION_HEIGHT * 4)
local sprite = settlement.rasterize(42, region, 2, {x = .5, y = .7, z = .9}, 4)
assert(#sprite == settlement.SIZE ^ 2 * 4)
local composite = settlement.in_landscape(landscape, map.REGION_WIDTH, map.REGION_HEIGHT, sprite, false)
assert(#composite == #landscape and composite ~= landscape)
local species = {id = 1, role = 'producer', habitats = {ocean = 1}}
local image = portrait.rasterize(species, 42)
assert(#image == portrait.SIZE ^ 2 * 4 and image == portrait.rasterize(species, 42))
print('Visual core tests passed')
