# Процедурные поверхностные декали

`procedural_decal.rasterize(kind, seed, width, height, options)` создаёт пиксельную RGBA-декаль и возвращает `rgba, width, height`. Выход использует premultiplied alpha и подходит для наложения на поверхности, упаковки в `texture_atlas` и передачи в `gui.new_texture`.

Поддерживаемые типы:

- `crack` — разветвлённые трещины камня и грунта;
- `rune` — круговой рунический знак;
- `scorch` — след ожога или взрыва;
- `moss` — моховые пятна;
- `puddle` — небольшая лужа с бликами;
- `footprints` — парный след шагов.

Палитры: `stone`, `soil`, `forest`, `ice`, `arcane`, `organic`. Размер каждой стороны — 16–256 пикселей. `seed` обеспечивает воспроизводимую вариативность; `opacity` задаёт общую прозрачность 0–1, `roughness` меняет неровность границ, `detail` принимает значения 1–4.

Пример генерации набора декалей и упаковки в атлас:

```lua
local decals = require "visual_core.procedural_decal"
local atlas = require "visual_core.texture_atlas"

local frames = {}
for index, kind in ipairs({ "crack", "rune", "scorch", "moss", "puddle", "footprints" }) do
    local rgba, width, height = decals.rasterize(kind, world_seed + index, 48, 48, {
        palette = "stone",
        detail = 3,
        opacity = 0.85,
    })
    frames[#frames + 1] = {
        id = kind, rgba = rgba, width = width, height = height,
    }
end

local rgba, width, height, placements = atlas.pack(frames, 256, 256, 2)
assert(#rgba == width * height * 4 and placements.rune)
```

Декали — независимые визуальные слои. Они не меняют геометрию, коллизии или состояние игровой симуляции. Размещайте их над поверхностью и под персонажами/объектами; для нескольких вариантов используйте разные seed и палитры.

Проверки: `lua5.1 tests/procedural_decal.lua`. Каталог содержит атлас всех шести типов.
