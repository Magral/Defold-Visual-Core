# Планетарная поверхность и слои окружения

Общие карты и визуальные слои уже разделены между модулями библиотеки. Собирайте только нужные слои, используя один исходный seed; задавайте разные производные seed, если нужны независимые вариации. Пример ниже связывает их без модели эволюции, игровых правил или новых типов ресурсов.

```lua
local surface = require "visual_core.procedural_texture"
local atmosphere = require "visual_core.atmosphere_texture"
local flora = require "visual_core.procedural_nature"
local field = require "visual_core.vegetation_field"

local seed = 418
local albedo, normal_map, height_map =
    surface.generate(128, 64, seed, {
        style = "organic", cells = 5, octaves = 4, strength = 3,
    })

local clouds, cloud_width, cloud_height =
    atmosphere.generate(128, 64, seed + 1, "storm", 0.8)

local plants, count = field.generate(seed + 2, 512, 256, {
    count = 80, margin = 12, min_distance = 10,
    cluster = 0.35, kinds = { "tree", "fern", "crystal" },
})
local first_plant = plants[1]
local sprite, sprite_width, sprite_height = flora.rasterize(
    first_plant.kind, seed + first_plant.id, 32, 40,
    { palette = "forest" })
```

`procedural_texture.generate` возвращает RGBA color, tangent-space normal map и grayscale height map; стили: stone, soil, organic, ice. Поверхность бесшовная по UV. `relief.render` принимает пользовательское поле высот и опциональную карту покрытия для освещённого RGBA-слоя. `volume_sprite.field` создаёт поле высот/покрытия из SDF-эллипсов и капсул, а `volume_sprite.generate` сразу строит объёмный спрайт.

`atmosphere_texture.generate` создаёт детерминированную облачную RGBA-карту в одной из погодных палитр. GUI-материал `atmosphere` рисует диск и атмосферный ореол; режим aurora использует тот же материал. Материал `organic` добавляет мембрану или биолюминесцентный слой.

`vegetation_field.generate` возвращает записи размещения с видом, позицией, масштабом, поворотом, фазой и отражением. `procedural_nature.rasterize` создаёт соответствующий пиксельный спрайт. Для вариативности используйте ID размещения как часть seed спрайта, чтобы один экземпляр сохранял вид при перезапуске.

Растровые слои можно загружать как отдельные GUI-текстуры и размещать собственными Sprite/GUI-компонентами. Модули не совмещают разные системы координат автоматически: масштаб, сферическую проекцию, видимую сторону планеты, границы облаков и сортировку слоёв определяет сцена игры. Для 2.5D глубины используйте `isometric.sort`; производительность и память измеряйте в целевом проекте.
