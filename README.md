# Defold Visual Core

Единая универсальная библиотека визуальных и runtime-компонентов для игр на Defold. Все публичные технологии находятся в общем пространстве имён `visual_core.*`: без проектных папок, специализированных пакетов и параллельных реализаций. Подключайте только нужные модули. Они принимают параметры и снимки данных, не меняют состояние симуляции и не требуют знания названия игры. Игровые правила, экраны, контент и модели данных остаются в репозиториях проектов.

| Модуль | Что можно переиспользовать |
| --- | --- |
| [sprite_lit_2d.material](visual_core/materials/sprite_lit_2d.material) | Лёгкое плоское динамическое освещение 2D-спрайтов |
| [sprite_normal_2d.material](visual_core/materials/sprite_normal_2d.material) | Тангенциальные normal maps для объёмного освещения 2D-спрайтов |
| [sprite_surface_2d.material](visual_core/materials/sprite_surface_2d.material) | Normal mapping, specular/roughness, AO и emission в одном мобильном материале; [API](docs/surface-material-2d.md) |
| [random.lua](visual_core/random.lua) | Детерминированные RNG-потоки, независимые ветви seed, обычный и взвешенный выбор, перемешивание |
| [noise.lua](visual_core/noise.lua) | Value/fBm/ridged/cellular noise и domain warping для процедурных полей |
| [procedural_audio.lua](visual_core/procedural_audio.lua) | Детерминированные WAV-эффекты: формы волн, частотный sweep, ADSR и шум; [API](docs/procedural-audio.md) |
| [audio_voices.lua](visual_core/audio_voices.lua) | Ограничение one-shot голосов и вытеснение по приоритету; [API](docs/audio-voices.md) |
| [geometry.lua](visual_core/geometry.lua) | Кривые, маршруты и проверки 2D-пересечений; [API](docs/procedural-geometry.md) |
| [vector2.lua](visual_core/vector2.lua) | Чистые 2D-векторные операции для перемещения и управления скоростью; [API](docs/vector2.md) |
| [save_slots.lua](visual_core/save_slots.lua) | Двухслотовые сохранения с ревизиями и проверкой чтения обратно; [API](docs/save-slots.md) |
| [scene_chunks.lua](visual_core/scene_chunks.lua) | Ограниченное разбиение визуальных описаний на чанки, отбор видимости, выбор LOD/impostor; [API](docs/scene-chunks.md) |
| [grid_search.lua](visual_core/grid_search.lua) | Заполнение связной области, кратчайший путь и поиск ближайшей проходимой клетки; [API](docs/grid-search.md) |
| [fixed_step.lua](visual_core/fixed_step.lua) | Ограниченный аккумулятор фиксированных шагов симуляции; [API](docs/fixed-step.md) |
| [color.lua](visual_core/color.lua) | Нормализованный RGBA, смешивание, градиенты, hex и premultiplied alpha |
| [raster.lua](visual_core/raster.lua) | RGBA-композиция, premultiply, crop, alpha bounds и nearest-neighbour scaling |
| [palette_map.lua](visual_core/palette_map.lua) | Перекраска пиксельных спрайтов по палитре с сохранением прозрачности |
| [isometric.lua](visual_core/isometric.lua) | Изометрическая проекция, выбор ромбов и сортировка объектов по глубине |
| [shadow.lua](visual_core/shadow.lua) | Мягкие контактные и высотные тени с направленной проекцией |
| [procedural_decal.lua](visual_core/procedural_decal.lua) | Пиксельные декали трещин, рун, ожогов, мха, луж и следов |
| [gui_pool.lua](visual_core/gui_pool.lua) | Переиспользование GUI-узлов с ограничением ёмкости |
| [pointer_capture.lua](visual_core/pointer_capture.lua), [touch_gestures.lua](visual_core/touch_gestures.lua), [virtual_joystick.lua](visual_core/virtual_joystick.lua) | Захват касания, tap/swipe/pinch и нормализованное направление; [UI API](docs/ui-input.md) |
| [object_pool.lua](visual_core/object_pool.lua) | Переиспользование Lua-объектов с лимитом созданных экземпляров; [API](docs/object-pool.md) |
| [frame_metrics.lua](visual_core/frame_metrics.lua) | Окно frame-time с mean, FPS и P50/P95/P99; [замеры](docs/performance-measurement.md) |
| [screen_layout.lua](visual_core/screen_layout.lua) | Safe Area и вписывание адаптивного интерфейса в разные экраны |
| [label_layout.lua](visual_core/label_layout.lua) | Приоритетные экранные подписи без пересечений с HUD и объектами; [API](docs/label-layout.md) |
| [dynamic_texture.lua](visual_core/dynamic_texture.lua) | Общий жизненный цикл динамических GUI-текстур и обновление по revision |
| [animation.lua](visual_core/animation.lua) | Универсальные easing-кривые, smoothstep, pulse и frame-rate independent damping |
| [jelly_motion.lua](visual_core/jelly_motion.lua) и [organic_motion.lua](visual_core/organic_motion.lua) | Пружинная деформация, дыхание, реакция на урон и поглощение |
| [impact.material](visual_core/materials/impact.material), [slash.material](visual_core/materials/slash.material), [lightning.material](visual_core/materials/lightning.material) | Процедурные ударные волны, энергетические дуги и электрические разряды |
| [atmosphere.material](visual_core/materials/atmosphere.material) | Диск, атмосфера, aurora и лучи света в режимах detail=1–5; [API лучей](docs/light-rays.md) |
| [biome_surface.material](visual_core/materials/biome_surface.material) | Процедурные поверхности четырёх биомных палитр без текстурных атласов |
| [procedural_outline.lua](visual_core/procedural_outline.lua) | Генерация внешней обводки и мягкого свечения из альфа-маски спрайта |
| [procedural_nature.lua](visual_core/procedural_nature.lua) и [vegetation_field.lua](visual_core/vegetation_field.lua) | Процедурные растения, кораллы, минералы и детерминированное размещение объектов в биоме |

[Единая архитектура](docs/universal-architecture.md) фиксирует общие принципы библиотеки. [Каталог API](docs/modules.md) описывает форматы входных данных и подключение в Defold. Шейдеры и материалы поставляются вместе с необходимыми ресурсами. Библиотека не содержит игровых проектов, экранов или симуляционных сценариев.

## Каталог эффектов

Откройте корневой `game.project` в Defold 1.14.1 и запустите сцену. Справа выбираются эффекты и растровые генераторы, под предпросмотром меняются профиль, сид и параметры. Каталог включает интерактивные примеры перекраски пиксельных персонажей и изометрической карты. Код библиотеки по-прежнему экспортируется из `visual_core/`.

- [Подключение модулей](docs/modules.md)
- [Аудит игр, источники и лицензии](docs/visual-audit.md)
- [Функциональные проверки](docs/functional-checks.md)
- [Измерения производительности](docs/performance-measurement.md)
- [Подключение по фиксированной версии](docs/library-integration.md)


## Планетарная поверхность, атмосфера и флора

Связующий пример для существующих генераторов рельефа и материала, атмосферных слоёв, мембран и размещения флоры — [планетарная визуальная сборка](docs/planetary-visuals.md).

## Динамическое 2D-освещение

Материал `sprite_lit_2d` использует встроенную систему Light components Defold. Демонстрационная сцена `demo/light_preview.collection` показывает ambient, point и spot lighting; инструкция и ограничения описаны в [документации](docs/lighting-2d.md).


## Normal mapping 2D

Материал `sprite_normal_2d` использует второй sampler `normal_sampler` и tangent-space normal map. Для двух атласов задайте совпадающие имена кадров через `rename_patterns`; демонстрация находится в `demo/normal_preview.collection`, подробности — в [документации](docs/normal-mapping-2d.md). Новый `sprite_surface_2d` объединяет normal map, specular, roughness, AO и emission; его трёхтекстурная демонстрация находится в `demo/surface_preview.collection`.


[Runtime-компоненты](docs/runtime-components.md) описывают пулы GUI-узлов, Safe Area и органическую анимацию.

Каталог содержит отдельные демонстрации трёх боевых эффектов; их параметры можно менять в реальном времени.


## Процедурные текстуры

[Генератор поверхностей](visual_core/procedural_texture.lua) создаёт согласованные RGBA-карты цвета, высоты и нормалей для камня, грунта, органики и льда. [LRU-кэш](visual_core/texture_cache.lua) ограничивает число и суммарный размер CPU-буферов. Два новых режима каталога показывают цвет и normal map одной поверхности. [API](docs/procedural-textures.md).

## Процедурные эффекты окружения

Новые GUI-материалы `fire`, `smoke`, `fog` и `dissolve` создают анимированные эффекты огня, дыма, низкого тумана и растворения без текстурных атласов. Они используют общий интерфейс `effects.apply/update`; примеры и ограничения описаны в [документации](docs/procedural-effects.md).

## Контуры и свечение спрайтов

`procedural_outline.lua` строит внешнюю обводку и отдельный мягкий glow-слой по альфа-маске RGBA-спрайта. Оба результата имеют прозрачные поля, пригодны для отображения под исходным спрайтом и могут быть кэшированы по исходному изображению и параметрам. [Документация](docs/procedural-outline.md).

## Камера, параллакс и магические эффекты

`camera_fx.lua` — плавное следование, изменение масштаба, затухающая тряска и ударный zoom; `parallax.lua` — смещение слоёв и повторяющиеся тайлы. Новые GUI-материалы `magic_circle` и `cracks` создают анимированные магические круги, орнаменты и светящиеся трещины без ассетов. [Документация](docs/camera-and-magic.md).

## Органика, минералы и маски света

`procedural_nature.lua` создаёт детерминированные пиксельные деревья, папоротники, грибы и кристаллы в четырёх палитрах. `light_mask.lua` генерирует premultiplied RGBA-маски радиального света, конуса и кольца. GUI-материал `organic` поддерживает два варианта: `membrane` и `bioluminescence`. [Документация](docs/nature-and-light-masks.md).

## Динамическая сборка атласов

`texture_atlas.lua` упаковывает RGBA-кадры в детерминированный атлас, возвращает UV-прямоугольники и расширяет края пикселей в padding для защиты от цветных швов. [Документация](docs/texture-atlas.md).

## Погода, облака и движение природы

Добавлены ограниченный детерминированный weather field для дождя, снега, песчаной бури и биолюминесцентных спор; генератор мягких облачных слоёв в пяти палитрах; wind sway для стеблей и листвы. Материал `water` получил отдельный режим анимированной подводной каустики без добавления нового GUI-материала. [Документация](docs/weather-and-nature.md).


## Морская растительность

Генератор природы поддерживает водоросли и кораллы в океанической палитре. `vegetation_motion.chain` рассчитывает последовательные смещения и углы сегментов для гибких стеблей, лиан и подводных растений. [Примеры](docs/weather-and-nature.md).


## Полярное сияние

Существующий материал `atmosphere` получил дополнительный режим анимированных полярных лент с прозрачной альфой. Он использует detail=4 и не требует отдельного GUI-материала.


## Процедурные поля растительности

Новый `vegetation_field.lua` раскладывает до 512 детерминированных экземпляров деревьев, папоротников, грибов, минералов, водорослей и кораллов с кластеризацией, дистанцией, масштабом и фазой анимации. [API и пример](docs/modules.md).


## Контактные и высотные тени

`shadow.lua` создаёт мягкие premultiplied RGBA-маски под деревьями, персонажами, кристаллами и летающими объектами. Высота управляет смещением, расширением и затуханием тени; направление света задаётся углом. [API и пример](docs/shadows.md). Каталог содержит отдельный режим предпросмотра с двумя объектами и их проекциями.


## Процедурные поверхностные декали

`procedural_decal.lua` создаёт шесть типов переиспользуемых пиксельных накладок: трещины, руны, ожоги, мох, лужи и следы. Доступны палитры камня, грунта, леса, льда, магии и органики; выход можно упаковать в существующий текстурный атлас. [API и пример](docs/procedural-decals.md).


## Единая универсальная основа

Процедурная генерация использует независимые детерминированные seed-потоки и общий набор noise-функций. Все генераторы пиксельных изображений могут использовать общие цветовые операции и RGBA-композицию. Runtime-компоненты имеют единые ограничения по памяти и качеству. Новые технологии добавляются в тот же каталог `visual_core/`, если они не содержат игровых правил и могут применяться через общий API.

Архитектурные принципы, полный набор областей возможностей и правила расширения описаны в [docs/universal-architecture.md](docs/universal-architecture.md).


### Процедурный объём и рельеф

[relief.lua](visual_core/relief.lua) освещает произвольные карты высот, а [volume_sprite.lua](visual_core/volume_sprite.lua) создаёт объёмные формы из плавно соединённых эллипсов и капсул, с отверстиями, фактурой и картами нормалей. [Документация API](docs/volume-sprites.md).


## Единый материал поверхностей 2D

`sprite_surface_2d.material` объединяет normal maps, specular, roughness, ambient occlusion и emission; `surface_material.lua` управляет параметрами, `surface_map.lua` упаковывает карты каналов. [Документация и подключение](docs/surface-material-2d.md).
