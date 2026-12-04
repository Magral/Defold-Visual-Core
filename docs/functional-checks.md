# Функциональные проверки

Библиотека проверяется на совместимость с **Defold 1.14.1** и целевой платформой **Android ARM64**.

## Автоматические проверки

- Синтаксис Lua 5.1 для модулей, демонстраций и тестов.
- Функциональные тесты процедурной генерации, анимации, геометрии, частиц, GUI-пула и Safe Area.
- Проверка детерминированности и форматов RGBA-генераторов.
- Сборка каталога Defold для WASM и Android ARM64.
- Запуск каталога в Chromium с переключением всех режимов и проверкой ошибок.
- Проверка Android-пакета, манифеста и ARM64 ELF.
- Функциональные тесты всех независимых модулей общей библиотеки, включая упаковку карт поверхностей и управление параметрами материала.
- Сборка отдельной сцены `sprite_surface_2d` для WASM и Android ARM64; браузерный smoke проверяет реакцию материала на перемещение point light.

## Локальный запуск

```sh
lua5.1 tests/run.lua
lua5.1 tests/runtime_modules.lua
lua5.1 tests/procedural_texture.lua
lua5.1 tests/procedural_outline.lua
lua5.1 tests/camera_fx.lua
lua5.1 tests/procedural_nature.lua
lua5.1 tests/light_mask.lua
lua5.1 tests/shadow.lua
lua5.1 tests/procedural_decal.lua
lua5.1 tests/texture_atlas.lua
lua5.1 tests/weather.lua
lua5.1 tests/atmosphere_texture.lua
lua5.1 tests/vegetation_motion.lua
lua5.1 tests/vegetation_field.lua
lua5.1 tests/label_layout.lua
lua5.1 tests/volume_sprite.lua
lua5.1 tests/surface_material.lua
lua5.1 tests/procedural_audio.lua
```

Используйте Bob **1.14.1** и JDK **25** для сборки. APK, создаваемые CI для проверки упаковки, остаются временными артефактами заданий и не публикуются.

В проекте не выполняются CPU/GPU-бенчмарки, замеры FPS или обязательные проверки на физических устройствах. Surface-material smoke проверяет компиляцию и изменение изображения при перемещении источника света, но не заменяет визуальную оценку и замеры производительности на целевом устройстве.
