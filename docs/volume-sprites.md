# Процедурный объём и рельеф

Универсальные независимые инструменты для растрового 2.5D-рендера.

- `relief.render(w,h,heights,options)`: произвольная карта высот в пикселях, 2–512 по каждой оси, построчно сверху вниз. Возвращает цвет, normal map, height map (RGBA8). Опции: coverage (массив 0..1), albedo_rgb (RGB8-строка), wrap (бесшовные края), low_color/high_color/rim_color (RGB-массивы 0..1), height_scale, strength, ambient, specular, gloss, rim_strength, opacity, light_x/light_y/light_z (+Y вверх, Z положителен).
- `volume_sprite.field(w,h,shapes,options)`: 1–32 эллипса или капсулы, координаты в пикселях, Y вниз. Эллипс: x,y,rx,ry,angle (радианы). Капсула: kind="capsule",x1,y1,x2,y2,radius. cut=true вычитает форму. Опции blend, bevel, depth (в пикселях), roughness (0..1), seed (целый), cells (1..64). Возвращает высоты и сглаженную маску.
- `volume_sprite.generate` объединяет обе операции и возвращает rgba,w,h,normal,height. Цвет premultiplied RGBA8; normal/height непрозрачные. Маска берётся из альфы цвета либо field. 

```lua
local Volume = require "visual_core.volume_sprite"
local color,w,h,normal,height = Volume.generate(128,128,{
    {x=60,y=64,rx=39,ry=34},
    {x=87,y=54,rx=23,ry=18,angle=0.4},
    {kind="capsule",x1=52,y1=70,x2=25,y2=94,radius=10},
}, {
    blend=12, bevel=28, depth=30, roughness=0.35, seed=77,
    low_color={0.04,0.16,0.17}, high_color={0.35,0.72,0.55},
    specular=0.5, rim_strength=0.35,
})
```

Применимо к скалам, клеткам, существам, объёмным иконкам, формам рельефа. Расчёт приближённый, не физический 3D-рендерер и не сферическая проекция карты. Генерировать при изменении параметров, кэшировать; не перегенерировать весь буфер каждый кадр. Lua 5.1; функциональные тесты и примеры в каталоге. Без измерений FPS.
