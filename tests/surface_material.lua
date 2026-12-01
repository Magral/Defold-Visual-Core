local SurfaceMap = require "visual_core.surface_map"
local SurfaceMaterial = require "visual_core.surface_material"

local packed = SurfaceMap.pack(2, 2, {
    specular = { 0, 0.25, 0.5, 1 },
    roughness = 0.1,
    ao = { 1, 0.8, 0.6, 0.4 },
    emission = { 0, 0.1, 0.5, 1 },
})
assert(#packed == 2 * 2 * 4)
local r, g, b, a = packed:byte(1, 4)
assert(r == 0 and g == 26 and b == 255 and a == 0)
r, g, b, a = packed:byte(13, 16)
assert(r == 255 and g == 26 and b == 102 and a == 255)

local neutral = SurfaceMap.neutral(2, 1)
assert(#neutral == 8)
assert(neutral == string.char(0, 255, 255, 0, 0, 255, 255, 0))
assert(not pcall(SurfaceMap.pack, 0, 1, {}))
assert(not pcall(SurfaceMap.pack, 1.5, 1, {}))
assert(not pcall(SurfaceMap.pack, 2, 2, { specular = { 0, 1 } }))
assert(not pcall(SurfaceMap.pack, 1, 1, { roughness = 1.1 }))
assert(not pcall(SurfaceMap.pack, 1, 1, { ao = 0 / 0 }))

local calls = {}
hash = function(value) return value end
vmath = { vector4 = function(x, y, z, w) return { x, y, z, w } end }
go = { set = function(url, property, value) calls[#calls + 1] = { url = url, property = property, value = value } end }
SurfaceMaterial.apply("#sprite", {
    specular_strength = 1.25, normal_strength = 0.9, ao_strength = 0.8,
    emission_strength = 1.6, emission_color = { 0.22, 0.95, 0.72 },
})
assert(#calls == 3)
assert(calls[1].url == "#sprite" and calls[1].property == "surface_params")
assert(calls[1].value[1] == 1.25 and calls[1].value[2] == 0.8 and calls[1].value[3] == 1.6)
assert(calls[2].property == "normal_params" and calls[2].value[1] == 0.9)
assert(calls[3].property == "emission_color")
assert(calls[3].value[1] == 0.22 and calls[3].value[2] == 0.95 and calls[3].value[3] == 0.72)

calls = {}
SurfaceMaterial.update("#sprite", { emission_strength = 0 })
assert(#calls == 3 and calls[1].value[3] == 0)
assert(not pcall(SurfaceMaterial.apply, nil, {}))
assert(not pcall(SurfaceMaterial.apply, "#sprite", { normal_strength = 2 }))
assert(not pcall(SurfaceMaterial.apply, "#sprite", { emission_color = "green" }))
print("PASS surface material and surface map")
