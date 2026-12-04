# Адаптивный интерфейс и ввод

Базовые UI-модули работают в координатах GUI и не зависят от экранов конкретной игры. Используйте `screen_layout.safe_bounds` для безопасной области и `label_layout.solve` для размещения подписей; готовые GUI-ноды можно переиспользовать через `gui_pool`.

## Захват указателя

`visual_core.pointer_capture` хранит соответствие pointer ID и элемента интерфейса. После hit-test при фазе `began` вызовите `capture`; при движении спрашивайте `owner`, не выполняя повторный hit-test; на `ended` вызовите `release`. Это сохраняет владельца drag-жеста, когда указатель выходит за границы кнопки. Максимум одновременных pointer ID ограничивается при создании.

```lua
local Capture = require "visual_core.pointer_capture"
local pointers = Capture.new(10)

-- В on_input, после hit-test:
if action.pressed then Capture.capture(pointers, action_id, button) end
local owner = Capture.owner(pointers, action_id)
if action.released then Capture.release(pointers, action_id) end
```

В Defold touch callback передавайте `action_id` как идентификатор касания. Для мыши используйте постоянный ID кнопки/устройства и очищайте захват при отпускании или потере фокуса.

## Жесты

`visual_core.touch_gestures` принимает события `began`, `moved`, `ended`, `cancelled` с координатами и временем в секундах. `feed` выдаёт `tap`, `swipe`, `pinch` или `cancel`; пороги настраиваются в `new`. Центр pinсh и масштаб относительны расстоянию между двумя активными касаниями. Передавайте корректные фазы отмены при потере фокуса или смене сцены. Все touch ID нужно освобождать и в `pointer_capture`.

## Виртуальный джойстик

`visual_core.virtual_joystick.direction(x, y, center_x, center_y, radius, deadzone)` возвращает `x, y, magnitude` в диапазоне -1..1. Вектор ограничивается единичной окружностью, применяется радиальная мёртвая зона; положительная ось Y направлена вверх. Модуль не создаёт ноды и не захватывает касание сам: используйте захват указателя, чтобы изолировать джойстик от кнопок.

```lua
local Joystick = require "visual_core.virtual_joystick"
local dx, dy, strength = Joystick.direction(touch_x, touch_y, base_x, base_y, 64, 0.16)
```

## Ограничения

Модуль жестов не маршрутизирует события из Defold Input Binding, не меняет input focus и не принимает решений игры. Размеры элементов и safe area должны быть преобразованы вызывающей стороной в одну систему координат. Удержание, двойное нажатие, edge gestures и свайпы для мыши можно добавить поверх того же потока без изменения базовой маршрутизации.
