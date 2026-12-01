# Подключение модулей

В проекте Defold добавьте ZIP-архив закреплённой ревизии в **Project → Dependencies** и выполните **Project → Fetch Libraries**. Корневой `game.project` экспортирует только `visual_core/`. Для выборочного копирования достаточно забрать нужные файлы в каталог `visual_core/` проекта. В обоих случаях планетарный генератор подключается через `require "visual_core.planet_map"`. Растровые модули используют стандартную библиотеку Lua, а материалы работают в GUI Defold. Репозиторий приватный, поэтому загрузка архива требует доступа к нему. Скрипт интеграции EON размещает модули в `scripts/` для совместимости с существующими точками входа.

## Поверхность планеты и космос

`planet_map.rasterize(regions, colors, seed, width, height, ocean_color, biome_layer, grid)` возвращает RGBA. Передавайте регионы строками с севера на юг и цвета в том же порядке. У региона требуется `biome`, а `elevation` и `temperature` влияют на рельеф и иней. Цвета задаются полями `r`, `g`, `b` в диапазоне от 0 до 1. `grid = { columns = ..., rows = ... }` задаёт размеры сетки. По умолчанию используется 16×8. При `biome_layer = true` включаются освещение рельефа, реки и облака.

`planet_map.space(seed)` создаёт звёздный фон. `planet_map.landscape(region, color, seed)` строит панораму. Панорама использует числовой `region.id` и строковый `region.biome`. Размеры этих текстур доступны как `SPACE_WIDTH` и `SPACE_HEIGHT`, `REGION_WIDTH` и `REGION_HEIGHT`.

## Палитры

`procedural_identity.palette(seed, climate)` принимает средние `temperature`, `moisture`, `ocean_share` в диапазоне от 0 до 1 и необязательное отклонение `temperature_anomaly`. Возвращает набор `biome_colors`, индекс палитры и подпись для кэша. `procedural_identity.planet(world)` адаптирует данные EON к тому же API.

## Организмы и поселения

`species_portrait.rasterize(species, seed)` принимает идентификатор, экологическую роль, необязательные `traits` и `habitats`. В числе признаков учитываются температурный оптимум, защита, атака и органы чувств. Предпочтение океана влияет на форму. Размер квадратного портрета доступен как `SIZE`.

`settlement_art.rasterize(seed, region, era, color, district_count)` принимает числовой идентификатор региона, биом, эпоху от 0 до 4, цвет с компонентами `x`, `y`, `z` от 0 до 1 и число районов от 1 до 7. Размер квадратной текстуры также доступен как `SIZE`.

`settlement_art.in_landscape(background, width, height, sprite, water)` встраивает поселение в непрозрачную RGBA-панораму с порядком строк снизу вверх. Передайте результат `settlement_art.rasterize` как `sprite`. Параметр `water` включает отражение на воде.

## Вывод в Defold

Генераторы возвращают строки байтов в формате RGBA. Прозрачные края рассчитаны для смешивания с предумноженной альфой. Для нового результата используйте `gui.new_texture`; для обновления уже выделенной текстуры используйте `gui.set_texture_data`. Интеграция EON показывает кэширование текстур по сиду и данным, влияющим на изображение.

```lua
local planet = require "visual_core.planet_map"
local identity = require "visual_core.procedural_identity"
local portrait = require "visual_core.species_portrait"
local settlement = require "visual_core.settlement_art"

local region = { id = 1, biome = "forest", elevation = 0.65 }
local palette = identity.palette(42, { temperature = 0.59, moisture = 0.65 })
local color = palette.biome_colors.forest
local surface = planet.rasterize({ region }, { color }, 42, 192, 128,
    palette.biome_colors.ocean, true, { columns = 1, rows = 1 })
local species = portrait.rasterize({ id = 1, role = "predator", traits = { defense = 0.65 } }, 42)
local city = settlement.rasterize(42, region, 2, { x = color.r, y = color.g, z = color.b }, 5)
local landscape = settlement.in_landscape(planet.landscape(region, color, 42),
    planet.REGION_WIDTH, planet.REGION_HEIGHT, city, false)
gui.new_texture("surface", 192, 128, "rgba", surface, true)
```

## Процедурные GUI-материалы

Зарегистрируйте нужный `.material` из `/visual_core/materials/` в разделе **Materials** GUI-сцены. В примере имя регистрации совпадает с именем файла. Для узла используйте Box с квадратом UV от 0 до 1. Каталог назначает белую текстуру 1×1 через `gui.new_texture`. Материалы используют стандартный GUI-проход и общий `effect.vp`. Вызов `apply` назначает материал и записывает параметры. Для последующих кадров вызывайте `update` в GUI-скрипте без повторного назначения материала.

| Материал | Эффект | Параметр `strength` |
| --- | --- | --- |
| `noise.material` | Интерполированный решёточный шум, до трёх октав | Пространственная частота |
| `water.material` | Анимированная поверхность с полосами пены | Интенсивность пены |
| `tissue.material` | Полупрозрачный процедурный силуэт с ядром и мембраной | Сила деформации |
| `atmosphere.material` | Освещённый диск, дымка и шумовая детализация | Непрозрачность атмосферного ореола |
| `vignette.material` | Локальное затемнение краёв поверх готового изображения | Интенсивность затемнения |

Время измеряется в секундах, `strength` ограничен диапазоном 0–1. Передавайте уровень детализации 1–3 и числовой сид. Виньетка использует только интенсивность. Отрисуйте её поверх нужной области отдельным слоем. Шум и вода непрозрачны. Ткань, атмосфера и виньетка возвращают предумноженную альфу для обычного GUI-смешивания. У материала нет чтения соседних пикселей или render target.

```lua
local effects = require "visual_core.effects"
local profile = require("visual_core.quality").profile("low", { vignette = true })

-- В init, после назначения текстуры узлам.
gui.set_enabled(water_node, profile.water)
effects.apply(water_node, "water", 0, 0.65, profile.detail, 42)
gui.set_enabled(vignette_node, profile.vignette)
effects.apply(vignette_node, "vignette", 0, 0.7, profile.detail, 42)

-- В update, только пока эффект включён.
if profile.water then effects.update(water_node, elapsed, 0.65, profile.detail, 42) end
```

## Анимация, геометрия и частицы

`animation.pulse(time, period, phase)` возвращает плавное периодическое значение 0–1. Время и период заданы в секундах, фаза измеряется в циклах. `geometry.ring` заполняет переданный массив парами координат в локальных единицах. Последнюю вершину соединяйте с первой. Амплитуда задаётся долей радиуса, фаза в радианах. Выход можно передать собственному построителю меша или отрисовать отрезками как в каталоге.

`particles.new(seed, capacity)` заранее выделяет пул. `burst` возвращает число добавленных элементов. После `update` занятые элементы находятся в `state.particles[1..state.count]`. При удалении частицы порядок слотов может меняться. При выключении эффекта вызывающий код скрывает узлы и прекращает обновление. Для бюджета 0 пул ничего не выделяет.

```lua
local animation = require "visual_core.animation"
local geometry = require "visual_core.geometry"
local particles = require "visual_core.particles"
local limits = require("visual_core.quality").profile("medium", { tissue = false })
local vertices = {}
local pool = particles.new(42, limits.particles)
particles.burst(pool, 12, 200, 120, 55, 1.4)

-- В update.
local scale = 1 + 0.2 * animation.pulse(elapsed, 2)
if limits.geometry then geometry.ring(vertices, limits.segments, 24 * scale, 0.3, elapsed) end
particles.update(pool, dt)
```

## Профили визуальных эффектов

`quality.profile` возвращает независимую таблицу настроек `low`, `medium` или `high`. Она задаёт художественную детализацию процедурного шума, число частиц и сегментов геометрии, а также состояние виньетки. Это пресеты внешнего вида; они не являются критериями производительности.


## Динамическое освещение 2D-спрайтов

Материал `/visual_core/materials/sprite_lit_2d.material` подключает встроенный `/builtins/materials/lighting.glsl`. Назначьте его компоненту Sprite и добавьте в сцену Ambient Light, Point Light или Spot Light. Дополнительный render script и render target не нужны.

Вершинный шейдер передаёт позицию спрайта в view space, а фрагментный рассчитывает ambient и Lambert diffuse для плоской нормали, направленной по +Z. В материале ограничено число одновременно вычисляемых направленных/точечных/spot источников: `MAX_LIGHT_COUNT = 4`. Ambient Light в этот лимит не входит.

**Ограничения:** это базовое плоское освещение без normal map, теней, occlusion и specular. Точечные источники располагайте выше плоскости спрайтов по Z. Подробности и демонстрация — [2D lighting](lighting-2d.md).


## Normal mapping 2D-спрайтов

Материал `/visual_core/materials/sprite_normal_2d.material` добавляет к цветовой текстуре второй sampler `normal_sampler`. В Sprite назначьте два атласа: `texture_sampler` — цвет, `normal_sampler` — tangent-space normal map. Кадры в обоих атласах должны иметь одинаковые имена. Для этого используйте `rename_patterns`, например `_color=` и `_normal=`.

Фрагментный шейдер восстанавливает tangent basis из производных позиции и UV (`dFdx`, `dFdy`), поэтому он учитывает вращение и масштаб спрайта в плоскости XY без дополнительных vertex attributes. Нормаль из текстуры переводится в view space и передаётся во встроенный `diffuse_lambert`. Используется до четырёх не-ambient источников света.

**Ограничения:** материал рассчитан на плоские 2D-спрайты и один tangent-space normal map. Нет теней, parallax, specular, normal-map atlasing с разными UV-геометриями и трёхмерных деформаций. Для обычных объектов без карты нормалей остаётся более дешёвый `sprite_lit_2d`. Демонстрация двух текстур и источников света — `demo/normal_preview.collection`.


## Пулы GUI-узлов и Safe Area

`gui_pool.new(create, maximum)` создаёт пул с фабрикой узлов и необязательной максимальной ёмкостью. `gui_pool.take(group)` возвращает слот с полем `node` или `nil`, если достигнут лимит. `gui_pool.finish(group)` скрывает неиспользованные узлы и сбрасывает счётчик текущего кадра. Созданные узлы переиспользуются; при повторном использовании пул включает их обратно. Сбрасывайте цвет, размер, позицию и пользовательские параметры в коде фабрики/потребителя.

`screen_layout.safe_bounds(window_width, window_height, scene_width, scene_height, safe_area, margin_x, margin_y)` переводит экранные системные отступы в координаты GUI-сцены с независимым масштабом X/Y. Возвращает `left, right, top, bottom`. Передавайте `window.get_safe_area()` и размеры окна в пикселях. При слишком больших inset граница схлопывается в центр соответствующей оси.

## Органическая анимация и эффекты

`jelly_motion.Jelly.new(rest_angle)` создаёт визуальную пружину. Вызывайте `state:step(dt, vx, vy)` с интервалом в секундах и скоростью в единицах мира в секунду. Пружина ограничивает большие интервалы и разбивает шаг на подшаги; `state:turn()` возвращает угол отклонения от исходного направления.

`organic_motion.breathing_scale/shape` дают плавное дыхание, `damage_shape(reaction)` — краткую реакцию на удар, `absorption_pose(progress, angle, entry, depth)` — позицию, масштаб и прозрачность поглощаемого объекта.

`effect_geometry.segment(ax, ay, bx, by, minimum_length)` возвращает центр, длину и угол луча либо `nil` для слишком короткого отрезка. `charge(remaining, duration)` преобразует оставшееся время в прогресс. `water_motion.flow(x, y, time)` даёт детерминированное поле скорости, а `wrap(position, center, half_extent)` зацикливает координату в области.

Примеры интеграции и тесты находятся в [Runtime-компонентах](runtime-components.md).


## Боевые эффекты

GUI-материалы `impact`, `slash` и `lightning` используют единый `effect_params`: время в секундах, сила 0–1, детализация профиля и seed. Применяйте их через `effects.apply(node, "impact", time, strength, detail, seed)`, а затем обновляйте через `effects.update`. Все три материала возвращают premultiplied alpha и не требуют текстурных атласов. Демонстрация находится в каталоге эффектов.


## Процедурные поверхности биомов

GUI-материал `biome_surface` генерирует многослойную поверхность из широких цветовых масс, средних форм рельефа, прожилок и минеральных включений. Seed выбирает одну из четырёх палитр: мох/лес, пустыня, лёд/океан или вулканическая порода. Детализация управляется профилем качества. Внешние текстуры и атласы не нужны.

## Процедурные текстуры и кэш

`procedural_texture.generate(width, height, seed, options)` возвращает три RGBA-строки: цвет, tangent-space normal map и высоту. Размеры 2–512, параметры `style`, `cells`, `octaves`, `strength`. `texture_cache.new(max_entries, max_bytes)` создаёт независимый LRU-кэш; `get`, `put`, `remove`, `clear` работают с CPU-данными. [Подробности](procedural-textures.md).

## Огонь, дым, туман и растворение

Материалы `fire`, `smoke`, `fog` и `dissolve` используют общий вызов `effects.apply/update`. Огонь и дым поднимаются по UV, туман смещает слои шума горизонтально, dissolve меняет порог шума по мере прогресса. Все эффекты возвращают предумноженную альфу и не требуют текстур. Параметр `time` для dissolve трактуется как время анимации, а не как абсолютный прогресс. См. [примеры](procedural-effects.md).

## Контур и свечение спрайта

`procedural_outline.generate(width, height, rgba, options)` принимает RGBA-изображение с альфа-маской и возвращает `outline_rgba, glow_rgba, output_width, output_height`. Используется двухпроходное расстояние до силуэта; результат расширяется padding, чтобы обводка не обрезалась. Цвета задаются компонентами 0–1. Подробнее: [генератор обводки](procedural-outline.md).

## Камера и параллакс

`camera_fx.new`, `target`, `shake`, `punch`, `step` управляют визуальным положением и масштабом. `parallax.offset` вычисляет смещение от исходной позиции камеры; `parallax.tiles` возвращает центры повторяющихся тайлов. Материалы `magic_circle` и `cracks` подключаются через `effects.apply/update`. [API](camera-and-magic.md).

## Растительность, минералы и световые маски

`procedural_nature.rasterize(kind, seed, width, height, options)` создаёт RGBA-спрайты `tree`, `fern`, `mushroom`, `crystal`, `kelp`, `coral` или `random`; палитры: `forest`, `desert`, `ice`, `alien`, `ocean`. `vegetation_field.generate(seed, width, height, options)` размещает до 512 растений детерминированно, с настройками кластеризации, минимальной дистанции, масштаба, видов и безопасного отступа. Возвращает массив размещений и фактическое количество; при слишком плотной раскладке количество может быть ниже запрошенного. `light_mask.generate(width, height, options)` создаёт radial, cone или ring маску с предумноженной альфой. Единый GUI-материал `organic` поддерживает варианты `membrane` и `bioluminescence`; подключайте их через `effects.apply/update` с соответствующим именем эффекта. [Подробности](nature-and-light-masks.md).

## Динамические текстурные атласы

`texture_atlas.pack(frames, max_width, max_height, padding)` принимает до 64 RGBA-кадров и возвращает `atlas_rgba, width, height, placements`. У каждого `placements[id]` есть пиксельные `x/y/width/height` и нормализованные UV `u0/v0/u1/v1`. Упаковка детерминирована, не вращает кадры и экструзирует крайние пиксели в padding. [API](texture-atlas.md).

## Погода, облака и растительность

`weather.new(seed, kind, capacity, width, height)` создаёт ограниченный детерминированный набор частиц `rain`, `snow`, `sandstorm` или `spores`; `weather.update(state, dt, wind)` обновляет позиции с wrap-around. `atmosphere_texture.generate(width,height,seed,style)` возвращает RGBA облачного слоя (`day`, `sunset`, `storm`, `alien`, `ice`). `vegetation_motion.sway(time,wind,amplitude,phase,frequency)` возвращает боковое смещение и угол наклона стебля; `batch` рассчитывает группу стеблей. Эффект подводной каустики использует существующий материал `water` и не увеличивает число GUI-материалов. [Руководство](weather-and-nature.md).


## Морская флора и сегментная анимация

`procedural_nature.rasterize("kelp"|"coral", seed, width, height, {palette="ocean"})` создаёт водоросли и ветвящиеся кораллы. `vegetation_motion.chain(time, wind, amplitude, segments, phase, frequency)` возвращает массив накопленных смещений по X (в длинах сегмента) и локальных углов в градусах от основания к верхушке. Число сегментов — 1–32. Пример интеграции — [погода и природа](weather-and-nature.md).


## Полярное сияние

Материал `atmosphere` поддерживает режим северного сияния при `detail = 4`. Используйте `effects.apply(node, "atmosphere", time, strength, 4, seed)`; при детализации 1–3 сохраняется обычный планетарный диск и атмосферный ореол. Режим использует тот же GUI-слот и не увеличивает число зарегистрированных материалов.


Пример генерации лесной поляны:

```lua
local field=require "visual_core.vegetation_field"
local plants,count=field.generate(world_seed,640,360,{
    count=90,margin=24,min_distance=14,cluster=0.65,
    scale_min=0.7,scale_max=1.35,
    kinds={"tree","fern","mushroom","crystal"},
})
for _,plant in ipairs(plants) do
    local sprite=require("visual_core.procedural_nature").rasterize(
        plant.kind,world_seed+plant.id,32,40,{palette="forest"})
    -- Разместите sprite с нижней точкой в plant.x / plant.y.
    -- plant.rotation задаётся в градусах, plant.phase — для движения ветром.
end
```
