# Векторы 2D

`visual_core.vector2` выполняет операции над координатами `x,y`, передавая числа и не создавая таблиц или Defold-векторов. Все аргументы должны быть конечными числами.

- `length_squared(x, y)` и `length(x, y)` возвращают квадрат длины и длину вектора.
- `normalize(x, y)` возвращает единичное направление и исходную длину. Для нулевого вектора возвращает `0, 0, 0`.
- `clamp_length(x, y, maximum)` ограничивает длину вектора и возвращает исходную длину третьим значением. `maximum` не может быть отрицательным.
- `move_towards(x, y, target_x, target_y, max_distance)` передвигает точку на ограниченную дистанцию, возвращает новую точку, оставшуюся дистанцию и флаг достижения цели. Не перелетает через цель.
- `rotate(x, y, radians)` поворачивает вектор на угол в радианах.

```lua
local Vector2 = require "visual_core.vector2"

local dx, dy, distance = Vector2.normalize(target_x - x, target_y - y)
local vx, vy = Vector2.clamp_length(input_x, input_y, 1)
local next_x, next_y, remaining, arrived =
    Vector2.move_towards(x, y, target_x, target_y, speed * dt)
```

Модуль предоставляет математику, но не определяет поведение сущности, скорость, столкновения или выбор цели.
