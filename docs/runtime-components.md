# Runtime-компоненты

Все модули не зависят от схемы конкретной игры. Они принимают координаты, время и значения, которые передаёт вызывающая игра; состояние симуляции остаётся у проекта.

## Переиспользование GUI-узлов

Создайте пул один раз в `init`. Фабрика должна вернуть заранее созданный GUI-узел. Пул включает новый узел при первом использовании и повторно включает его после скрытия.

```lua
local Pool = require "visual_core.gui_pool"

function init(self)
    self.hit_sparks = Pool.new(function()
        local node = gui.new_box_node(vmath.vector3(), vmath.vector3(8, 8, 0))
        return node
    end, 24)
end

function update(self, dt)
    -- Сначала заполните пул эффектами текущего кадра.
    local slot = Pool.take(self.hit_sparks)
    if slot then
        gui.set_position(slot.node, vmath.vector3(120, 80, 0))
    end
    -- После формирования всех эффектов кадра спрячьте остаток.
    Pool.finish(self.hit_sparks)
end
```

Вызовите `finish` после последнего потребителя пула за кадр. Если `take` вернул `nil`, лимит исчерпан — пропустите второстепенный эффект. При повторном использовании сбрасывайте свойства узла, которые менял предыдущий эффект.

## Safe Area

```lua
local Layout = require "visual_core.screen_layout"

local left, right, top, bottom = Layout.safe_bounds(
    window_width, window_height, gui_width, gui_height,
    window.get_safe_area(), 24, 20
)
gui.set_position(left_button, vmath.vector3(left, bottom + 32, 0))
gui.set_position(right_button, vmath.vector3(right, bottom + 32, 0))
```

Размеры окна передавайте в пикселях, размеры GUI — в единицах сцены. Модуль переводит системные отступы отдельно по каждой оси. Если inset перекрывает доступную область, соответствующая граница схлопывается в центр, а не пересекается.

## Органическая анимация

```lua
local Jelly = require "visual_core.jelly_motion"
local Organic = require "visual_core.organic_motion"

function init(self)
    self.motion = Jelly.new(0)
end

function update(self, dt)
    self.motion:step(dt, self.velocity.x, self.velocity.y)
    local sx, sy = Organic.breathing_shape(self.motion.clock, self.seed, 0.018)
    go.set_scale(vmath.vector3(sx, sy, 1))
    go.set_rotation(vmath.quat_rotation_z(self.motion:turn()))
end
```

`jelly_motion` хранит только визуальное состояние: угол, пружину деформации и запаздывание. Скорость должна быть выражена в единицах мира в секунду. Игровая физика и позиция объекта не изменяются.

`organic_motion.absorption_pose` возвращает `x, y, scale, opacity`; `damage_shape` — `scale_x, scale_y`. Вызывающий код решает, когда запускать и завершать анимацию.

## Ограниченная очередь работ

`visual_core.work_queue` распределяет CPU-задачи порциями между кадрами и ограничивает число ожидающих работ. Callback получает unit budget и возвращает `done, consumed_units`; незавершённая задача возвращается в конец FIFO. `run(queue, budget, max_jobs)` ограничивает суммарные операции и количество вызовов. Это бюджет единиц работы, а не времени в миллисекундах. Смотрите [подробный API](work-queue.md).

## Фиксированный шаг симуляции

`fixed_step` накапливает `dt`, вызывает callback фиксированными порциями и ограничивает число шагов на кадр. Модуль возвращает остаточную долю для интерполяции и сообщает, сколько времени отбросил после слишком длинного кадра. Игровое состояние и снимки для интерполяции остаются в проекте. Смотрите [руководство](fixed-step.md).

## Поиск по сетке

Для четырёхсвязных клеточных карт используйте `grid_search.flood_fill` для достижимой области или `grid_search.shortest_path` для кратчайшего пути. Оба алгоритма принимают предикат проходимости, ограничивают число раскрываемых клеток и не хранят состояние между вызовами. Для взвешенных переходов или диагоналей задайте собственный поиск. `nearest_walkable` находит клетку по квадратным кольцам вокруг заданной позиции; он проверяет проходимость, но не гарантирует связный путь. Подробный формат результатов описан в [руководстве](grid-search.md).

## Приоритетное распределение звуков

`audio_voices` ограничивает число одновременных one-shot звуков. При заполненном пуле низкоприоритетный запрос пропускается; более важный может вытеснить только звук с меньшим приоритетом. Завершившийся голос освобождается callback-ом `sound.play` либо вызовом `finish` из `on_message`. Подробности и обработка ошибок — в [руководстве](audio-voices.md).

## Пул временных Lua-объектов

`object_pool` предназначен для повторно используемых записей в горячих участках кода. Задайте предел при создании пула, а `prepare` используйте для сброса полей при выдаче:

```lua
local Pool = require "visual_core.object_pool"
local records = Pool.new(function() return {} end, 128, function(record)
    record.x, record.y, record.age = nil, nil, nil
end)

local record = Pool.take(records)
if record then
    record.x, record.y = x, y
    -- После последнего использования в этом кадре или событии:
    Pool.release(records, record)
end
```

Когда все объекты заняты, `take` возвращает `nil`; вызывающий код решает, можно ли пропустить необязательную работу. `release` возвращает `false` для чужих и уже освобождённых объектов. Пул не создаёт и не удаляет игровые объекты Defold. Для GUI-узлов используйте `gui_pool`.

## Проверки

```sh
lua5.1 tests/runtime_modules.lua
lua5.1 tests/run.lua
```

Тесты проверяют лимит пула, повторное включение узлов, Safe Area с нестандартными inset, устойчивость пружины к большому dt и крайние случаи геометрических функций.
