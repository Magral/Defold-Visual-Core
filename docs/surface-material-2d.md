# Универсальный материал поверхностей 2D

`sprite_surface_2d.material` объединяет normal mapping, динамическое освещение Defold, Blinn–Phong specular, roughness, ambient occlusion и emission. Материал рассчитан на обычный 2D Sprite component (`tags: tile`) и использует три синхронных sampler-а.

## Карты и каналы

| Sampler / канал | Назначение |
| --- | --- |
| `texture_sampler` | Базовый цвет RGBA |
| `normal_sampler` | Tangent-space normal map: RGB, плоская нормаль примерно (128, 128, 255) |
| `surface_sampler.R` | Сила specular, 0–1 |
| `surface_sampler.G` | Roughness, 0 = гладкая поверхность, 1 = матовая |
| `surface_sampler.B` | Ambient occlusion, 0 = углубление, 1 = без затемнения |
| `surface_sampler.A` | Маска emission, 0–1 |

Surface map — линейные данные, не цветовая текстура. Не применяйте к ней цветокоррекцию или lossy-компрессию. Все три атласа должны иметь совпадающие имена кадров, размеры и UV-развёртку.

## Подключение в Sprite component

Назначьте материал и три текстуры по именам sampler-ов:

```text
material: "/visual_core/materials/sprite_surface_2d.material"
textures {
  sampler: "texture_sampler"
  texture: "/assets/organism_color.atlas"
}
textures {
  sampler: "normal_sampler"
  texture: "/assets/organism_normal.atlas"
}
textures {
  sampler: "surface_sampler"
  texture: "/assets/organism_surface.atlas"
}
```

## Параметры во время игры

```lua
local Surface = require "visual_core.surface_material"

function init(self)
    Surface.apply("#sprite", {
        specular_strength = 1.25,
        normal_strength = 0.9,
        ao_strength = 0.8,
        emission_strength = 1.6,
        emission_color = { 0.22, 0.95, 0.72 },
    })
end

-- Плавно менять параметры можно тем же вызовом в update/сообщении.
Surface.update("#sprite", {
    specular_strength = 0.8,
    ao_strength = 1.0,
    emission_strength = 0.0,
})
```

Флаг `surface_material` в `quality.profile(name, overrides)` позволяет потребителю отключить материал для упрощённого режима без изменения остальных эффектов; решение о фактической замене материала остаётся за игрой.

Параметры: `specular_strength` 0–4 (по умолчанию 1), `normal_strength` 0–1 (1), `ao_strength` 0–1 (1), `emission_strength` 0–8 (0), `emission_color` — RGB 0–1 (белый). `apply` и `update` устанавливают только material constants; сами текстуры назначаются Sprite component через sampler names.

## Генерация surface map

`visual_core.surface_map` упаковывает четыре скалярных канала в RGBA8-строку для динамической текстуры или собственного экспортера:

```lua
local SurfaceMap = require "visual_core.surface_map"
local bytes = SurfaceMap.pack(width, height, {
    specular = specular_pixels, -- массив width * height или одно число
    roughness = roughness_pixels,
    ao = ao_pixels,
    emission = emission_pixels,
})
-- Каналы можно опускать: specular=0, roughness=1, ao=1, emission=0.
local neutral = SurfaceMap.neutral(width, height)
```

## Демонстрация

Откройте `demo/surface_preview.collection` в Defold либо запустите отдельную smoke-сборку с настройками `tests/surface-preview.settings`. На сфере используются согласованные цветовая, normal и surface-карты; перемещение point light меняет diffuse и specular освещение. Сборка проверяется для WASM и Android ARM64. Браузерный smoke сохраняет скриншот `surface-preview.png` в артефакты CI.

## Освещение и стоимость

Материал использует встроенный `/builtins/materials/lighting.glsl`: ambient, directional, point и spot lights, до четырёх источников на пиксель. AO влияет на ambient-компонент, а не искусственно затемняет прямые источники. Specular — недорогая Blinn–Phong аппроксимация, roughness управляет шириной блика. Emission добавляется после освещения и не создаёт bloom автоматически: для ореола используйте отдельный glow/outline слой.

Это мобильный 2.5D-материал, не полноценный metallic-roughness PBR. На спрайт добавляются два дополнительных sampler-а и несколько арифметических операций на фрагмент; используйте общие атласы, отключайте не нужные каналы нулевыми параметрами и избегайте избыточных больших полупрозрачных спрайтов. Реальную стоимость проверяйте на целевом Android-устройстве.
