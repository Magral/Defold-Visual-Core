# Контур и свечение спрайта

`procedural_outline.generate(width, height, rgba, options)` строит два отдельных RGBA-слоя на основе альфа-маски изображения. Первый — чёткая внешняя обводка, второй — мягкое свечение. Оба слоя имеют прозрачный padding, поэтому могут размещаться под исходным Sprite или GUI-узлом.

```lua
local outline = require "visual_core.procedural_outline"
local edge, glow, width, height = outline.generate(sprite_width, sprite_height, sprite_rgba, {
    outline_width = 3,
    glow_radius = 18,
    padding = 18,
    glow_strength = 0.7,
    outline_color = { r = 0.2, g = 0.85, b = 1.0 },
    glow_color = { r = 0.1, g = 0.5, b = 1.0 },
})
gui.new_texture("sprite_outline", width, height, "rgba", edge, true)
gui.new_texture("sprite_glow", width, height, "rgba", glow, true)
```

Параметры:
- `outline_width`: толщина контура от 0.5 до 32 пикселей, по умолчанию 3.
- `glow_radius`: радиус свечения 1–48 пикселей, по умолчанию 18.
- `padding`: прозрачное поле вокруг исходника; должно быть не меньше максимума из glow_radius и outline_width.
- `glow_strength`: интенсивность свечения 0–1.
- `glow_falloff`: скорость затухания, по умолчанию 38% радиуса.
- `alpha_threshold`: порог непрозрачности исходника 1–255.
- `outline_color`, `glow_color`: RGB-таблицы с каналами 0–1.

Алгоритм использует двухпроходное chamfer distance transform по альфа-маске. Цветовые каналы выходных изображений уже умножены на альфу. Отображайте слои позади оригинального спрайта; glow размещайте ниже outline. Генератор принимает отдельное RGBA-изображение, а не атлас: обрабатывайте каждый кадр до сборки атласа, чтобы контур не захватывал соседние кадры.

Каталог показывает один процедурный силуэт в режимах Sprite outline и Sprite glow. Функциональные тесты проверяют формат, padding, отсутствие заливки исходного силуэта, детерминированность и полностью прозрачный вход.
