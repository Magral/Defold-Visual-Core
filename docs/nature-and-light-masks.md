# Процедурная природа, минералы и свет

## Пиксельные спрайты

```lua
local nature=require "visual_core.procedural_nature"
local rgba,width,height=nature.rasterize("tree",42,96,96,{palette="forest"})
gui.new_texture("tree",width,height,"rgba",rgba,true)
```

Поддерживаются `tree`, `fern`, `mushroom`, `crystal`, `kelp`, `coral` и `random`. Последний выбирает один из шести типов по seed. Палитры `forest`, `desert`, `ice`, `alien`, `ocean` задают цветовую группу. Kelp и coral используют отдельную морскую палитру.

`vegetation_field.generate(seed, width, height, options)` строит детерминированную раскладку растений: до 512 экземпляров, безопасные отступы, минимальное расстояние, кластеризация, масштаб, поворот, фаза ветра и выбор типа. Возвращает `placements, count`; если заданная дистанция не позволяет разместить все экземпляры, возвращается фактически доступное количество. Генератор создаёт прозрачный фон, контурные формы и пиксельные светотени; результат детерминирован для одинаковых аргументов. Можно получать отдельные спрайты для размещения в мире, а не только цельный тайл.

## Световые маски

```lua
local masks=require "visual_core.light_mask"
local rgba=masks.generate(128,128,{
    kind="cone", direction=0, angle=math.pi/3, radius=0.48,
    color={r=0.3,g=0.7,b=1}, falloff=1.6
})
gui.new_texture("light_mask",128,128,"rgba",rgba,true)
```

Варианты: `radial`, `cone`, `ring`. Координаты центра нормализованы 0–1, направление в радианах, угол конуса в радианах. Цветовые каналы premultiplied alpha. Маску можно выводить как GUI-спрайт/оверлей или передать в собственный материал освещения. Это текстура маски, а не самостоятельный источник света Defold.

## Органические материалы

Единый `organic.material` поддерживает два варианта: `membrane` создаёт полупрозрачную мембрану с краевым ободком и прожилками, а `bioluminescence` — пульсирующие световые пятна и волокна. Оба используют общий API:

```lua
local effects=require "visual_core.effects"
effects.apply(node,"organic",0,0.8,3,42)
-- В update:
effects.update(node,elapsed,0.8,2,42)
```

Узлам назначьте белую 1×1 текстуру и зарегистрируйте материалы в GUI-сцене. Выходные цвета используют premultiplied alpha.
