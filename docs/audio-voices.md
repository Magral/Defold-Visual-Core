# Приоритетные one-shot звуки

`visual_core.audio_voices` ограничивает число одновременных коротких звуков и не даёт тихому второстепенному эффекту вытеснить более важный.

```lua
local Voices = require "visual_core.audio_voices"
local voices = Voices.new({
    play = sound.play,
    stop = sound.stop,
}, 6)

local played, play_id = Voices.play(voices, "/audio#hit", 40, { gain = 0.5 })
if not played then
    -- "capacity" или "priority": звук пропущен, активные голоса не меняются.
end

-- В on_message можно освободить голос по окончании звука:
if message_id == hash("sound_done") then
    Voices.finish(voices, message.play_id)
end
```

`new(backend, capacity)` принимает таблицу с функциями `play(url, properties, callback)` и `stop(url, { play_id = id })`. Вместимость — от 0 до 64 голосов. `play(pool, url, priority, properties)` использует свободное место или останавливает самый слабый активный голос, только если новый приоритет выше. При равном приоритете новый звук пропускается. Возвращаемое значение: `true, play_id, evicted_id` при запуске либо `false, reason` при отказе.

Переданный callback автоматически передаёт `message.play_id` в `finish`. Вызовите `finish(pool, id)` вручную, если проект обрабатывает завершение звука в своём `on_message`. Повторный и устаревший ID ничего не меняет. `stop_all` останавливает известные голоса и возвращает число остановленных и число неудачных остановок; `active` возвращает активное число и лимит.

Голоса сравниваются по приоритету, а при равном приоритете вытесняемым кандидатом становится самый старый среди наименее важных. Приоритеты задаёт игра. Компонент не определяет cue по игровым событиям, не управляет фоновыми петлями, громкостью каналов и паузой симуляции.

Тест: `lua5.1 tests/runtime_modules.lua`.
