# Подключение модулей

Список сторонних Defold-пакетов, которые дополняют или заменяют отдельные уровни Visual Core, см. в [внешнем каталоге экосистемы](external-ecosystem.md).

Общая библиотека состоит из независимых Lua-модулей и GUI-материалов. В проекте Defold добавьте ZIP-архив закреплённой ревизии в **Project → Dependencies** и выполните **Project → Fetch Libraries** либо скопируйте только нужные файлы в каталог `visual_core/`. Корневой `game.project` экспортирует каталог `visual_core/`; демонстрационные сцены и тесты не являются зависимостями игровых проектов.

Все растровые генераторы возвращают RGBA-строки и не изменяют состояние игровой симуляции. Seed задаёт воспроизводимую вариативность. Проверяйте размер буфера как `width * height * 4`; прозрачные результаты рассчитаны на premultiplied alpha, если это указано в описании конкретного модуля. Архитектура и правила добавления общих технологий описаны в [universal-architecture.md](universal-architecture.md).

## Универсальные базовые инструменты

- [grid_search.lua](../visual_core/grid_search.lua) находит связную область, кратчайший путь и ближайшую проходимую клетку; [API](grid-search.md).
- [vector2.lua](../visual_core/vector2.lua) предоставляет векторную длину, нормализацию, ограничение скорости и движение к точке без создания таблиц; [API](vector2.md).

- [random.lua](../visual_core/random.lua) создаёт независимые детерминированные RNG-потоки. `fork(label)` получает повторяемую дочернюю последовательность, не расходуя состояние родителя; `clone()` копирует текущее состояние. `weighted_pick(entries, weight_key)` выбирает элемент пропорционально его неотрицательному весу; [API](weighted-selection.md).
- [noise.lua](../visual_core/noise.lua) предоставляет непрерывные 2D value noise, fBm, ridged noise, cellular noise и domain warping. Для бесшовных полей задаются целочисленные `period_x` и `period_y`.
- [procedural_audio.lua](../visual_core/procedural_audio.lua) создаёт детерминированные короткие WAV PCM-эффекты и ADSR-огибающие; [API и пример](procedural-audio.md).
- [audio_voices.lua](../visual_core/audio_voices.lua) ограничивает число коротких звуков и вытесняет активный голос только звуком с более высоким приоритетом; [API](audio-voices.md).
- [geometry.lua](../visual_core/geometry.lua) задаёт кольца, кривые Безье и Catmull–Rom, равномерные маршруты, поиск ближайшей точки с фильтром и проверки 2D-пересечений; [API и пример](procedural-geometry.md).
- [color.lua](../visual_core/color.lua) использует нормализованные RGBA-каналы 0..1, смешивание, градиенты, преобразование hex/bytes и операции premultiplied alpha.
- [raster.lua](../visual_core/raster.lua) работает с RGBA-строками: premultiply/unpremultiply, source-over композиция, nearest-neighbour масштабирование, crop и alpha bounds. Функция `composite` ожидает premultiplied-alpha у обоих входных буферов.

Пример независимой процедурной генерации:

```lua
local Random = require "visual_core.random"
local Noise = require "visual_core.noise"
local Color = require "visual_core.color"

local root = Random.new(planet_seed)
local terrain_rng = root:fork("terrain")
local flora_rng = root:fork("flora")

local terrain = Noise.fbm(0.25, 0.75, terrain_rng:next_integer(), {
    octaves = 5, frequency = 1, lacunarity = 2, persistence = 0.5,
    period_x = 4, period_y = 4,
})
local biome_color = Color.gradient({
    { at = 0, color = Color.from_hex("#183B57") },
    { at = 0.5, color = Color.from_hex("#4B875B") },
    { at = 1, color = Color.from_hex("#D8C78B") },
}, terrain)
local variation = flora_rng:float(0.9, 1.1)
```

Дочерние RNG-потоки подходят для независимых слоёв генерации: добавление случайных деталей в один слой не меняет последовательность другого. Noise-функции чистые и не хранят глобального состояния.

## Процедурные поверхности

- [palette_map.lua](../visual_core/palette_map.lua) перекрашивает RGBA-спрайты по точной RGB-палитре, сохраняя исходную альфу и не затрагивая цвета вне исходного набора.

- [procedural_texture.lua](../visual_core/procedural_texture.lua) создаёт согласованные цветовые, высотные и normal-карты для камня, грунта, органики и льда.
- [procedural_decal.lua](../visual_core/procedural_decal.lua) генерирует пиксельные декали трещин, рун, ожогов, мха, луж и следов с шестью палитрами.
- [texture_cache.lua](../visual_core/texture_cache.lua) предоставляет ограниченный LRU-кэш RGBA-буферов по ключу и объёму памяти.
- [procedural_nature.lua](../visual_core/procedural_nature.lua) генерирует пиксельные деревья, папоротники, грибы, кристаллы, водоросли и кораллы.
- [vegetation_field.lua](../visual_core/vegetation_field.lua) размещает растительность по seed с кластеризацией, минимальным расстоянием, масштабом и безопасными отступами.
- [atmosphere_texture.lua](../visual_core/atmosphere_texture.lua) генерирует облачные и атмосферные RGBA-слои в нескольких погодных палитрах.
- [Сборка планетарных слоёв](planetary-visuals.md) показывает совместную работу карт материала, рельефа, атмосферы и флоры.

## Эффекты и освещение

- [light_mask.lua](../visual_core/light_mask.lua) создаёт радиальные, конические и кольцевые маски света.
- [shadow.lua](../visual_core/shadow.lua) создаёт мягкие контактные и высотные тени с проекцией от направления света.
- [atmosphere.material](../visual_core/materials/atmosphere.material) поддерживает режим локальных веерных лучей при detail=5; [API и ограничения](light-rays.md).
- [procedural_outline.lua](../visual_core/procedural_outline.lua) строит контур и мягкое свечение по альфа-маске спрайта.
- [weather.lua](../visual_core/weather.lua) и [vegetation_motion.lua](../visual_core/vegetation_motion.lua) обеспечивают детерминированное движение частиц погоды и сегментной растительности.
- [effects.lua](../visual_core/effects.lua) задаёт единый интерфейс применения и обновления GUI-материалов.

## UI и ввод

- [screen_layout.lua](../visual_core/screen_layout.lua) переводит Safe Area и вписывает эталонный экран; [label_layout.lua](../visual_core/label_layout.lua) размещает подписи без перекрытий.
- [pointer_capture.lua](../visual_core/pointer_capture.lua) закрепляет pointer ID за UI-целью до завершения касания; [touch_gestures.lua](../visual_core/touch_gestures.lua) распознаёт tap, swipe и pinch.
- [virtual_joystick.lua](../visual_core/virtual_joystick.lua) преобразует касание в ограниченный нормализованный вектор с deadzone. [Руководство по UI и вводу](ui-input.md).

## Runtime-компоненты

- [fixed_step.lua](../visual_core/fixed_step.lua) распределяет ограниченные фиксированные шаги симуляции и возвращает долю для интерполяции; [API](fixed-step.md).

- [save_slots.lua](../visual_core/save_slots.lua) переключает запись между двумя слотами, выбирает самую свежую проверенную ревизию и подтверждает новую запись чтением; [API](save-slots.md).

- [audio_voices.lua](../visual_core/audio_voices.lua) распределяет ограниченные голоса коротких звуков по приоритету; [API](audio-voices.md).

- [object_pool.lua](../visual_core/object_pool.lua) переиспользует временные Lua-объекты с конечным лимитом; [API](object-pool.md).

- [gui_pool.lua](../visual_core/gui_pool.lua) переиспользует GUI-узлы с ограниченной ёмкостью.
- [dynamic_texture.lua](../visual_core/dynamic_texture.lua) централизует создание и обновление динамических GUI-текстур; revision позволяет пропускать повторную загрузку неизменившегося буфера; invalidation помечает данные устаревшими, сохраняя созданный GPU-ресурс для безопасного обновления. Параметр `flip_vertically` настраивает ориентацию при загрузке.
- [animation.lua](../visual_core/animation.lua) предоставляет общие easing-кривые, smoothstep, pulse и независимое от FPS экспоненциальное сглаживание.
- [screen_layout.lua](../visual_core/screen_layout.lua) рассчитывает адаптивную область интерфейса с учётом Safe Area.
- [camera_fx.lua](../visual_core/camera_fx.lua) и [parallax.lua](../visual_core/parallax.lua) реализуют плавное движение камеры, ударный zoom, тряску и параллакс.
- [jelly_motion.lua](../visual_core/jelly_motion.lua) и [organic_motion.lua](../visual_core/organic_motion.lua) предоставляют независимые от конкретной игры модели органической деформации.

## Пример подключения растрового модуля

```lua
local nature = require "visual_core.procedural_nature"
local field = require "visual_core.vegetation_field"

local pixels, width, height = nature.rasterize("fern", 42, 64, 80, {
    palette = "forest",
})
local placements, count = field.generate(42, 640, 360, {
    count = 80,
    margin = 24,
    min_distance = 14,
    cluster = 0.6,
    kinds = { "tree", "fern", "mushroom", "crystal" },
})

assert(#pixels == width * height * 4)
assert(count <= 80)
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

## Перекраска палитры пиксельных спрайтов

`palette_map.remap(rgba, width, height, source_palette, target_palette)` возвращает `remapped_rgba, changed_pixels`. Обе палитры — массивы из 1–64 цветов с целочисленными каналами `r`, `g`, `b` в диапазоне 0–255. Цвет с индексом N в целевой палитре заменяет цвет N в исходной. Сопоставление точное; цвета, которых нет в исходной палитре, остаются без изменений. Исходная альфа каждого пикселя сохраняется, а полностью прозрачные пиксели не перекрашиваются. Дубликаты в исходной палитре и буферы с неверным размером отклоняются.

Модуль подходит для цветовых вариантов одного пиксельного спрайта: редкости предметов, фракций, разновидностей противников и биомных расцветок. Сгенерированный RGBA-результат можно сохранить в текстурный кэш и передать в `gui.new_texture` или `gui.set_texture_data`.

## Изометрическая сетка и порядок отрисовки

`isometric.project(tile_x, tile_y, tile_width, tile_height, origin_x, origin_y, elevation)` переводит координаты сетки в экранные координаты. `isometric.unproject` выполняет обратное преобразование с учётом того же смещения высоты. Размеры тайла, начало координат и высота задаются в единицах GUI; ось Y направлена вверх, положительная высота поднимает точку. Начало координат и высота необязательны и по умолчанию равны нулю.

`isometric.diamond_contains(screen_x, screen_y, center_x, center_y, tile_width, tile_height)` проверяет попадание точки в ромбовидную область тайла. `isometric.depth_key(tile_x, tile_y)` возвращает диагональную глубину. `isometric.sort(items)` возвращает новый массив в порядке от дальних опорных точек к ближним; каждому элементу нужны `tile_x` и `tile_y`, а необязательный `order` задаёт порядок объектов на одной диагонали. Исходный массив не изменяется, равные ключи сортируются стабильно.

```lua
local iso = require "visual_core.isometric"
local screen_x, screen_y = iso.project(tile_x, tile_y, 64, 32, origin_x, origin_y, height)
local tile_x, tile_y = iso.unproject(screen_x, screen_y, 64, 32, origin_x, origin_y, height)
local draw_order = iso.sort(objects) -- objects use tile_x / tile_y ground anchors
```


## Контактные и высотные тени

`shadow.generate(width, height, options)` возвращает premultiplied RGBA-маску. `height = 0` создаёт контактную тень; положительная высота смещает и расширяет её в сторону, противоположную свету. Настраиваются точка опоры, радиусы, мягкость края, цвет и затухание. [Параметры и пример](shadows.md).


## Размещение экранных подписей

[`visual_core.label_layout`](label-layout.md) расставляет подписи по приоритету, избегая препятствий, HUD и других подписей, сохраняет допустимое предыдущее направление и ограничивает количество видимых элементов. Не зависит от Defold GUI API.


## Процедурный объём и рельеф

[relief.lua](../visual_core/relief.lua) и [volume_sprite.lua](../visual_core/volume_sprite.lua) предоставляют общий 2.5D-рендерер карт высот и композицию органических и геометрических форм. [Контракт, параметры и примеры](volume-sprites.md).


## Единый материал поверхностей 2D

- [sprite_surface_2d.material](../visual_core/materials/sprite_surface_2d.material) объединяет normal mapping, динамические источники света, specular/roughness, ambient occlusion и emission.
- [surface_material.lua](../visual_core/surface_material.lua) устанавливает material constants спрайта; [surface_map.lua](../visual_core/surface_map.lua) упаковывает specular, roughness, AO и emission в линейную RGBA8-карту.
- [Подключение трёх sampler-ов, диапазоны параметров и пример](surface-material-2d.md).


## Индекс дополнительных универсальных модулей

- [`effect_geometry.lua`](../visual_core/effect_geometry.lua) — построение сегментов лучей и нормализация прогресса зарядки.
- [`geometry.lua`](../visual_core/geometry.lua) — кольца, кривые Безье и Catmull–Rom, равномерная выборка маршрутов; [API](procedural-geometry.md).
- [`isometric.lua`](../visual_core/isometric.lua) — проекция и обратная проекция сетки, выбор ромбов, ключ глубины и стабильная сортировка.
- [`label_layout.lua`](../visual_core/label_layout.lua) — размещение экранных подписей с приоритетами, препятствиями и сохранением прежних позиций; [подробный API](label-layout.md).
- [`particles.lua`](../visual_core/particles.lua) — ограниченный детерминированный пул частиц с burst и обновлением по dt.
- [`quality.lua`](../visual_core/quality.lua) — профили low/medium/high и независимые флаги включения эффектов.
- [`texture_atlas.lua`](../visual_core/texture_atlas.lua) — детерминированная упаковка RGBA-кадров с экструзией краёв.
- [`water_motion.lua`](../visual_core/water_motion.lua) — процедурное поле течения и зацикливание координат.

## Пространственный индекс и диагностика кадра

- [scene_chunks.lua](../visual_core/scene_chunks.lua) — статические описания визуальных объектов по чанкам, пересечение с камерой и выбор LOD/impostor; [API](scene-chunks.md).
- [spatial_grid.lua](../visual_core/spatial_grid.lua) — ограниченный точечный индекс для подвижных объектов и отбора видимости.
- [frame_metrics.lua](../visual_core/frame_metrics.lua) — окно интервалов update, FPS и P50/P95/P99.

[API и примеры](shared-runtime.md) · [План расширения](expansion-roadmap.md).
