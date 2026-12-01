# Defold Visual Core

Общая библиотека визуальных компонентов для игр на Defold. Подключайте только нужные модули из `visual_core/`. Они принимают данные игры, не меняют состояние симуляции и не требуют проекта EON.

| Модуль | Что можно переиспользовать |
| --- | --- |
| [planet_map.lua](visual_core/planet_map.lua) | Поверхности и рельеф планет, атмосфера, освещение, звёздный фон и панорамы биомов |
| [procedural_identity.lua](visual_core/procedural_identity.lua) | Детерминированная палитра биомов из сида и климата |
| [species_portrait.lua](visual_core/species_portrait.lua) | Портреты организмов из среды обитания и признаков |
| [settlement_art.lua](visual_core/settlement_art.lua) | Иллюстрации поселений из биома, населения и технологической эпохи |
| [sprite_lit_2d.material](visual_core/materials/sprite_lit_2d.material) | Лёгкое плоское динамическое освещение 2D-спрайтов |
| [sprite_normal_2d.material](visual_core/materials/sprite_normal_2d.material) | Тангенциальные normal maps для объёмного освещения 2D-спрайтов |
| [gui_pool.lua](visual_core/gui_pool.lua) | Переиспользование GUI-узлов с ограничением ёмкости |
| [screen_layout.lua](visual_core/screen_layout.lua) | Адаптивные границы интерфейса с учётом Safe Area |
| [jelly_motion.lua](visual_core/jelly_motion.lua) и [organic_motion.lua](visual_core/organic_motion.lua) | Пружинная деформация, дыхание, реакция на урон и поглощение |
| [impact.material](visual_core/materials/impact.material), [slash.material](visual_core/materials/slash.material), [lightning.material](visual_core/materials/lightning.material) | Процедурные ударные волны, энергетические дуги и электрические разряды |
| [biome_surface.material](visual_core/materials/biome_surface.material) | Процедурные поверхности четырёх биомных палитр без текстурных атласов |
| [procedural_outline.lua](visual_core/procedural_outline.lua) | Генерация внешней обводки и мягкого свечения из альфа-маски спрайта |
| [procedural_nature.lua](visual_core/procedural_nature.lua) и [vegetation_field.lua](visual_core/vegetation_field.lua) | Процедурные растения, кораллы, минералы и детерминированное размещение объектов в биоме |

[Каталог API](docs/modules.md) описывает форматы входных данных и подключение в Defold. Шейдеры и материалы можно добавлять как отдельные компоненты вместе с ресурсами, от которых они зависят. Текущее освещение планет вычисляется в Lua при генерации текстуры.

## Интеграция EON

`integration/eon/` содержит пример подключения, GUI, ассеты со шрифтом и лицензией, профили 16:9 и 20:9 и интеграционные тесты. [Утверждённый эталон EON](docs/design/EON-UI-REFERENCE.md) включает два концепт-листа. Симуляция загружается из закреплённой ревизии EON, указанной в `fixture-revision.txt`. Происхождение перенесённой версии записано в `visual-source.txt`.

```sh
bash integration/eon/prepare.sh /tmp/eon-visual-fixture
cd /tmp/eon-visual-fixture
lua5.1 tests/run.lua
```

Workflow настроен на Defold 1.14.1, проверку ARM64 ABI, запуск на Android и захват кадров в обоих профилях. В интеграции задан лимит 60 FPS. Промежуточные APK остаются внутри заданий CI.

## Каталог эффектов

Откройте корневой `game.project` в Defold 1.14.1 и запустите сцену. Справа выбираются эффекты и растровые генераторы, под предпросмотром меняются профиль, сид и параметры. Код библиотеки по-прежнему экспортируется из `visual_core/`.

- [Подключение модулей](docs/modules.md)
- [Аудит игр, источники и лицензии](docs/visual-audit.md)
- [Функциональные проверки](docs/functional-checks.md)


## Динамическое 2D-освещение

Материал `sprite_lit_2d` использует встроенную систему Light components Defold. Демонстрационная сцена `demo/light_preview.collection` показывает ambient, point и spot lighting; инструкция и ограничения описаны в [документации](docs/lighting-2d.md).


## Normal mapping 2D

Материал `sprite_normal_2d` использует второй sampler `normal_sampler` и tangent-space normal map. Для двух атласов задайте совпадающие имена кадров через `rename_patterns`; демонстрация находится в `demo/normal_preview.collection`, подробности — в [документации](docs/normal-mapping-2d.md).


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
