# Аудит графических решений

| Источник | Что пригодно к переиспользованию | Результат |
| --- | --- | --- |
| [Исторические EON-растеризаторы](https://github.com/Magral/EON/tree/main/scripts) | Поверхность планеты, климатические палитры, портреты видов и иллюстрации поселений | Эти модули являются частью модели и визуального контракта EON. Их улучшенные версии возвращены в `Magral/EON/scripts/`; из общей библиотеки удалены вместе с EON-интеграцией. |
| [EON, ada2cd6](https://github.com/Magral/EON/tree/ada2cd6332b21be8c0ce614e60d416534edb22dd) | Кэш растров по сиду и визуальным параметрам, повторное выделение через `gui.set_texture_data`, отдельное обновление маркеров миграции | Пригодны модели кэширования и разделение обновлений. Маркеры `sync_migration_particles` читают игровые потоки регионов, поэтому новая нейтральная система частиц принимает координаты и не зависит от схемы EON. |
| [Microgen, defold-1.5.7](https://github.com/Magral/Microgen/tree/defold-1.5.7/prototypes/defold) | `main/run/ocean.lua` переиспользует узлы воды, `main/tissue_motion.lua` синхронизирует деформацию, `main/anatomy.fp` собирает органический силуэт | Переносима организация обновлений. Привязки к камере, пигментам и анатомии принадлежат игре. Корневой лицензии на перенос исходников релиза не найдено. |
| [Ветка интеграции Microgen, b022c31](https://github.com/Magral/Defold-Visual-Core/tree/b022c3191274808380eafe86409ac88cea2a9db3) | Атласные вода и ткань, пружины, пул GUI и геометрия индикаторов | Ветка уже содержит профильные модули. Новые эффекты строят рисунок без атласа, частицы хранят состояние движения, генератор строит контур из вершин. Атласы и исходники ветки в каталог не перенесены. |

## Внешние материалы

| Источник | Лицензия и принятое решение |
| --- | --- |
| [Stylized Water Shader, Asset Portal](https://defold.com/assets/stylized_water_shader/) · [репозиторий](https://github.com/selimanac/defold-stylized-water-shader) | MIT по файлу LICENSE репозитория и карточке. Вода с пеной и бликами подходит для более сложной поверхности. Для дешёвого фона реализованы синусоидальные волны и пена без текстурных выборок. |
| [Light and Shadows](https://defold.com/assets/lightandshadows/) · [Basic Lights 2D](https://defold.com/examples/render/basic_lights_2d/) | Asset Portal указывает MIT для Light and Shadows. Для динамических источников подходит официальный пример компонентов света. Для предпросмотра планеты достаточно аналитической нормали, диффузного освещения и ореола. |
| [Defold Examples](https://github.com/defold/defold-examples/blob/master/LICENSE.txt) · [Post-processing](https://defold.com/examples/render/post_processing/) · [Meshes](https://defold.com/manuals/mesh/) | Файл LICENSE.txt перечисляет условия Defold Additional Materials для пяти проектов и CC0 для ресурсов Kenney. Изучено применение render target и полноэкранного прохода. Для виньетки хватает GUI-наложения без выделения буфера. API мешей подходит для потребителей геометрии, а каталог показывает контур на GUI. |
| [webgl-noise](https://github.com/stegu/webgl-noise/blob/master/LICENSE) · [deffx](https://github.com/subsoap/deffx) | MIT для webgl-noise с сохранением уведомлений при переносе, CC0 1.0 по корневому LICENSE deffx. Simplex и набор эффектов deffx рассмотрены как альтернативы. Реализация ограничена интерполяцией значений на решётке и тремя октавами. |
| [Inigo Quilez, Behind Elevated](https://iquilezles.org/articles/function2009/function2009.pdf) | Исследованы решёточный шум и многооктавная детализация для процедурного рельефа. Разрешение на перенос конкретных фрагментов не установлено. Использованы общие математические приёмы в собственной реализации. |
| [Shadertoy](https://www.shadertoy.com/) · [Terms](https://www.shadertoy.com/terms) | Источник визуальных референсов. Условия и лицензии конкретных шейдеров не удалось надёжно подтвердить. Код и изображения из Shadertoy не включены. |

Новые Lua-модули, GLSL и GUI-ресурсы написаны для библиотеки. Демо использует встроенный шрифт Defold. Сторонние файлы, нативные расширения и изменения движка для сборки каталога не требуются.


## Дополнительные графические технологии

| Источник | Лицензия и решение |
| --- | --- |
| [Defold Basic Lights 2D](https://defold.com/examples/render/basic_lights_2d/) · [исходники](https://github.com/defold/examples/tree/master/render/basic_lights_2d) | CC0-1.0 по лицензии официального каталога примеров. Адаптированы вершинный/фрагментный шейдеры и материал с использованием встроенного `lighting.glsl`. Сцена демонстрирует Ambient, Point и Spot Lights. |


## Normal mapping для 2D

| Источник | Что использовано |
| --- | --- |
| [Defold multi-textured sprites](https://defold.com/manuals/sprite/#multi-textured-sprites) · [Multiple Sprite Samplers](https://github.com/defold/examples/tree/master/sprite/samplers) | Второй именованный sampler в Sprite-компоненте; цветовой и normal-атласы используют совпадающие frame IDs через rename patterns. |
| [Defold built-in lighting.glsl](https://github.com/defold/defold/blob/dev/engine/engine/content/builtins/materials/lighting.glsl) | Штатный LightBuffer, ambient и Lambert diffuse. Новый материал не дублирует API источников света. |


## Переиспользуемые runtime-компоненты

| Источник | Что перенесено | Решение |
| --- | --- | --- |
| [Ветка Microgen visual integration](https://github.com/Magral/Defold-Visual-Core/tree/integration/microgen-visual-core) | Пул GUI-узлов, расчёт Safe Area, пружинная деформация, кривые дыхания/поглощения, геометрия лучей и поле течения | Перенесены только независимые от Microgen алгоритмы. Ссылки на игровые сущности, анатомию, камеру, ресурсы и игровые состояния не включались. Добавлены отдельные Lua 5.1 unit tests. |


## Процедурные боевые эффекты

| Компонент | Реализация |
| --- | --- |
| `impact.material` | Радиальная ударная волна, расширяющееся кольцо, короткие лучи |
| `slash.material` | Анимированная дуга энергетического разреза с сужением концов |
| `lightning.material` | Разряд с процедурным шумовым контуром и ответвлением |

Все эффекты написаны на GLSL для GUI-прохода и используют общий `effect_params`; сторонние текстуры и код не перенесены.


## Процедурная поверхность биома

| Компонент | Реализация |
| --- | --- |
| `biome_surface.material` | Четыре seed-зависимые палитры, многомасштабный value noise, strata, минеральные вкрапления и трещины |

Шейдер использует локальный `noise.glsl`; внешние изображения и сторонний код не добавляются.


## Простые 2D-пересечения

| Источник | Наблюдение | Решение |
| --- | --- | --- |
| [EXODUS, `sector_navigation.lua`](https://github.com/Magral/exodus/blob/abd7a34f5170e2e8a38f647086b2a08ff847db40/world/sector_navigation.lua) | Проверки круга около точки и пересечения отрезка с круглыми ледяными препятствиями | `geometry` получила чистые предикаты круга, отрезка и circle-AABB с обработкой касания. Ледяные полки и правила движения не переносились. |
| [Arcane Genome, `dungeon.lua`](https://github.com/Magral/Arcane-Genome/blob/b93a171b2205a311f5d446187fd3d7b129e48512/game/dungeon.lua) | Триггеры рядом с точками, динамический круглый блокер и проходимость клеток | Добавлены общие расстояния и форма-круг/прямоугольник. Карта, игровая логика и выбор места появления остаются в данже. |
| [Microgen, `simulation.lua`](https://github.com/Magral/Microgen/blob/3d0583ffefa43a5b191cadd59c88dc3be1330334/prototypes/defold/main/run/simulation.lua) и [Shattered Realms, `projectile.script`](https://github.com/Magral/Shattered-Realms/blob/a4fc624c91a8ed56b1b6833fe2344edba2a9e30a/combat/projectile.script) | Повторные запросы квадратов расстояния, радиусов взаимодействия и близости попадания | Общий API расширяет существующий `geometry.lua`; логика оружия, агро, урона и наград не включалась. |

Предикаты написаны независимо и не используют Defold API. Суммарная полезность подтверждена запросами на нескольких игровых проектах.

## Двухслотовые сохранения

| Источник | Повторяющаяся задача | Решение |
| --- | --- | --- |
| [Microgen, `run/save_store.lua`](https://github.com/Magral/Microgen/blob/main/prototypes/defold/main/run/save_store.lua) | Хранит два кандидата с ревизиями; пишет только неактивный слот и сравнивает прочитанный профиль до фиксации активной ревизии | `save_slots` предоставляет две независимые точки записи, проверку ревизии и payload после чтения. |
| [EXODUS, `persistence/storage.lua`](https://github.com/Magral/exodus/blob/main/persistence/storage.lua) | Читает слоты A/B, мигрирует доменный профиль, увеличивает revision, проверяет запись чтением и при необходимости зеркалирует второй слот | Модуль закрывает общий журнал и верификацию; схема профиля, миграция и выбор момента репликации остаются в игре. |

Валидатор payload и backend ввода/вывода задаются проектом. Библиотека не знает полей сохранения и обновляет in-memory ревизию только после успешной записи и точной проверки прочитанного значения.

## Векторная математика для движения

| Источник | Повторяющаяся операция | Решение |
| --- | --- | --- |
| [Microgen, `run/combat_math.lua`](https://github.com/Magral/Microgen/blob/main/prototypes/defold/main/run/combat_math.lua) | `normal(x,y)` возвращает единичное направление и исходную длину, обрабатывая нулевой вектор | В `vector2.normalize` добавлен тот же нейтральный контракт без Microgen-типа точки. |
| [Shattered Realms, `world/movement.lua` и `combat/enemy_ai.lua`](https://github.com/Magral/Shattered-Realms) | Направление ввода ограничивается единичной длиной, а подход и отступление вычисляют нормальный вектор к цели | `clamp_length` ограничивает диагональное перемещение, `move_towards` ограничивает шаг и не допускает перелёта через цель. |
| [Arcane Genome, `game/combat.lua`](https://github.com/Magral/Arcane-Genome/blob/main/game/combat.lua) | Враг нормализует направление к игроку, затем корректирует его для бокового движения и повторно нормализует | Общие операции доступны как числа `x,y`; фазовые и боевые решения остаются в игре. |

Модуль не создаёт Defold-векторы и не аллоцирует таблицы; игровые обновления сохраняют выбор цели, скоростей и поведения.

## Фиксированный шаг времени

| Источник | Наблюдение | Решение |
| --- | --- | --- |
| [EXODUS, `core/clock.lua`](https://github.com/Magral/exodus/blob/abd7a34f5170e2e8a38f647086b2a08ff847db40/core/clock.lua) | Симуляция использует аккумулятор, ограничение времени кадра и максимум четыре шага за обновление | В `fixed_step` добавлен общий аккумулятор с параметрами шага, лимитом catch-up и интерполяционной долей. Игровые обновления остаются callback-ом проекта; исходный файл не переносился. |
| [Microgen, `simulation.lua`](https://github.com/Magral/Microgen/blob/3d0583ffefa43a5b191cadd59c88dc3be1330334/prototypes/defold/main/run/simulation.lua) | Текущая симуляция ограничивает `dt`, но использует переменный шаг | Фиксированная частота не навязывается игре; модуль подключается только там, где она нужна. |

Новый helper не меняет игровой код и не заявляет о детерминизме внешней симуляции.

## Связность клеточных карт и маршруты

| Источник | Повторяющаяся задача | Решение |
| --- | --- | --- |
| [Microgen, `world.lua`](https://github.com/Magral/Microgen/blob/3d0583ffefa43a5b191cadd59c88dc3be1330334/prototypes/defold/main/run/world.lua) | Четырёхсвязный обход свободных клеток для проверки связности мира | В `grid_search.flood_fill` добавлен общий обход с координатным предикатом и лимитом раскрытий. Алгоритм реализован независимо; генерация мира и случайные коридоры Microgen не переносились. |
| [Arcane Genome, `dungeon.lua`](https://github.com/Magral/Arcane-Genome/blob/b93a171b2205a311f5d446187fd3d7b129e48512/game/dungeon.lua) | Поиск доступной области комнатной сетки после расстановки препятствий | Библиотека дополнена общим `shortest_path` для равностоимостных четырёхсвязных клеток. Биомы, награды, карты и правила данжа остаются в игре. |
| [Shattered Realms, `dungeon_layout.lua`](https://github.com/Magral/Shattered-Realms/blob/a4fc624c91a8ed56b1b6833fe2344edba2a9e30a/world/dungeon_layout.lua) | Граф комнат разворачивается в изометрические клетки и коридоры | Сохранена игровая геометрия; поиск маршрута не дублирует этот генератор. |

Новый модуль принимает только размеры, координаты и callback проходимости; он не знает типы комнат, сущности, биомы или правила боя.

В Arcane Genome `nearest_walkable` расширяет квадратные кольца вокруг точки; в EXODUS `clear_spawn` проверяет несколько проектных смещений по вертикали, а Shattered Realms выбирает активный слот по дистанции, лимиту и cooldown. Общая функция ограничена клеточными картами и не заменяет эти два игровых правила.

## Выбор по весам

| Источник | Повторяющаяся задача | Решение |
| --- | --- | --- |
| [Microgen, `run/rewards.lua`](https://github.com/Magral/Microgen/blob/main/prototypes/defold/main/run/rewards.lua) | Качество награды выбирается по дробным весам, пересчитанным из уровня | RNG получил общий weighted_pick с поддержкой любого поля веса. |
| [Shattered Realms, `loot/generator.lua`](https://github.com/Magral/Shattered-Realms/blob/main/loot/generator.lua) | Редкость предметов и уникальные эффекты выбираются по целочисленным весам | Тот же метод работает с целочисленными и дробными весами; состав таблиц, баланс и правила дропа остаются в игре. |

Взвешенный выбор использует переданный RNG-поток, не меняет входную таблицу и возвращает выбранную запись с индексом. Нулевые веса пропускаются; отрицательные, бесконечные и полностью нулевые веса отклоняются.

## Аудио и ограничение голосов

| Источник | Что повторяется | Решение |
| --- | --- | --- |
| [Microgen, `prototypes/defold/main/run/audio.lua`](https://github.com/Magral/Microgen/blob/main/prototypes/defold/main/run/audio.lua) | Ограничение числа одновременных эффектов и защита важных cue от слабых | В библиотеку добавлен независимо написанный `audio_voices` с инъекцией backend-а Defold. Классификация игровых событий, gain конкретных клипов, движение организма и очереди Microgen не переносились. |
| [EON, `scripts/audio_director.lua`](https://github.com/Magral/EON/blob/main/scripts/audio_director.lua) и [`audio_settings.lua`](https://github.com/Magral/EON/blob/main/scripts/audio_settings.lua) | Выбор эмбиента из состояния мира и настройки громкости | Биомная логика, состояние цивилизации и хранение настроек специфичны для EON; в общей библиотеке не дублируются. |

Новый менеджер принимает URL, числовой приоритет и backend. Скопированного игрового кода и внешних зависимостей нет.

## Завершённые независимые технологии Visual Core

| Компонент | Реализация и происхождение |
| --- | --- |
| `sprite_surface_2d` | Собственная мобильная комбинация tangent-space normal mapping, встроенного Defold LightBuffer, Blinn–Phong specular, roughness, ambient occlusion и emission. Используется штатный `lighting.glsl`; сторонний код не переносился. |
| `surface_map.lua` | Собственная упаковка specular/roughness/AO/emission в линейную RGBA8-карту. |
| `volume_sprite.lua` и `relief.lua` | Собственные растровые генераторы органических форм, сглаженных вырезов, высотных полей, карт нормалей и рельефного освещения. |
