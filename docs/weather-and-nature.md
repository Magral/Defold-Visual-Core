# Погода, облака и движение природы

## Детерминированные погодные частицы

```lua
local weather=require "visual_core.weather"
local field=weather.new(42,"snow",48,600,428)
function update(self,dt)
    weather.update(field,dt,36)
    for i=1,field.count do
        local flake=field.particles[i]
        -- Draw or update a pooled GUI node at flake.x / flake.y.
    end
end
```

Типы: `rain`, `snow`, `sandstorm`, `spores`. Вместимость ограничена 128 частицами, размеры области — 32–2048 пикселей. Частицы создаются сразу в пределах поля, а при выходе за границу переносятся на противоположную сторону. Обновление детерминировано и принимает ветер в диапазоне -200..200. В игровых сценах используйте общий пул GUI-узлов, а не создавайте и удаляйте узел на каждом кадре.

## Облачные слои

```lua
local clouds=require "visual_core.atmosphere_texture"
local rgba,width,height=clouds.generate(160,96,42,"storm",1.25)
gui.new_texture("cloud_layer",width,height,"rgba",rgba,true)
```

Палитры: `day`, `sunset`, `storm`, `alien`, `ice`. Необязательный `density_scale` находится в диапазоне 0–2 и позволяет управлять плотностью облаков. Генератор возвращает мягкие полупрозрачные облака на прозрачном фоне. Используйте несколько слоёв с разными seed, скоростями и масштабами для параллакса. Текстура статична; движение слоя реализуйте смещением GUI-узла или UV в собственном материале.

## Ветер и листва

```lua
local motion=require "visual_core.vegetation_motion"
local offset,angle=motion.sway(elapsed,wind,0.8,phase,1.7)
gui.set_position(node,vmath.vector3(base_x+offset,base_y,0))
gui.set_rotation(node,vmath.vector3(0,0,angle))
```

`wind` находится в диапазоне -2..2, amplitude — 0..2. Разные phase и frequency дают неодновременное покачивание травы, ветвей и подводных растений. Для реалистичного сгиба размещайте pivot спрайта у основания стебля.

## Подводная каустика

Материал `water` поддерживает усиленный режим detail > 3.5: он добавляет движущиеся интерференционные световые пятна. В каталоге режим `caustics` использует тот же зарегистрированный материал с detail=4. Это позволяет сохранить лимит GUI-сцены в 16 материалов. Эффект предназначен для слоя освещения на дне водоёма; это не физическое отражение или рефракция поверхности воды.


## Подводная растительность и сегментное сгибание

```lua
local nature=require "visual_core.procedural_nature"
local motion=require "visual_core.vegetation_motion"
local kelp,w,h=nature.rasterize("kelp",42,96,96,{palette="ocean"})
local offsets,angles=motion.chain(elapsed,current,0.8,8,0.4,1.05)
-- Для составного стебля создайте отдельный узел на каждый сегмент.
for i=1,#offsets do
    gui.set_position(segments[i],vmath.vector3(base_x+offsets[i]*segment_length,
        base_y-i*segment_length,0))
    gui.set_rotation(segments[i],vmath.vector3(0,0,angles[i]))
end
```

Процедурный генератор дополнен формами `kelp` и `coral`, рассчитанными на океаническую палитру. `vegetation_motion.chain` возвращает накопленные горизонтальные смещения в длинах сегмента и локальные углы в градусах для 1–32 звеньев. Корень почти неподвижен, изгиб плавно нарастает к верхушке; разные seed/phase создают несинхронное движение водорослей.


## Полярное сияние

Материал `atmosphere` имеет дополнительный режим `detail = 4`, который переключает его с планетарного диска на прозрачные движущиеся ленты северного сияния. Режим каталога `aurora` использует существующий материал, поэтому не требует дополнительного GUI-слота.

```lua
local effects=require "visual_core.effects"
effects.apply(sky_node,"atmosphere",0,0.85,4,42)
-- В update:
effects.update(sky_node,elapsed,0.85,4,42)
```

Эффект рисуется на прозрачном фоне с предумноженной альфой. Разместите его поверх звёздного неба и под облачными слоями.


## Процедурные поля растительности

`vegetation_field.generate(seed,width,height,options)` создаёт детерминированную раскладку деревьев, папоротников, грибов, кристаллов, водорослей и кораллов. Управляйте количеством (0–512), отступом от границ, минимальной дистанцией между объектами, кластеризацией (0–1), диапазоном масштаба и списком допустимых видов. Каждое размещение содержит координаты, вид, масштаб, угол в градусах, фазу ветра и флаг отражения. Результат пригоден для сортировки по Y в изометрической сцене.
