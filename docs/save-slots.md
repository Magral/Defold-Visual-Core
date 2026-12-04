# Двухслотовые сохранения

`visual_core.save_slots.new(backend, paths, options)` создаёт журнал из двух независимых файлов. Он читает обе записи, выбирает валидную запись с большей ревизией и при сохранении заменяет только неактивный слот. Успех фиксируется в памяти только после повторного чтения и точного сравнения payload.

`backend` должен предоставлять `load(path)` и `save(path, record)`. Оба метода вызываются защищённо; `save` должен вернуть строго `true` при успехе. Для Defold передайте `sys` или адаптер над ним. `paths` — массив из двух разных путей, например `sys.get_save_file("my_game", "profile.a")` и `...` `profile.b`.

Поля журнальной записи зарезервированы модулем: `format`, `revision`, `payload`. По умолчанию payload должен быть таблицей. Опция `validate(payload, revision)` проверяет требования проекта и должна вернуть `true` для принятой записи. Нормализацию и миграции выполняйте отдельно. Опция `equals(expected, actual)` заменяет структурное сравнение после записи, если проекту нужно собственное сравнение.

```lua
local SaveSlots = require "visual_core.save_slots"
local store = SaveSlots.new(sys, {
    sys.get_save_file("my_game", "profile.a"),
    sys.get_save_file("my_game", "profile.b"),
}, {
    validate = function(profile)
        return type(profile.coins) == "number" and profile.coins >= 0
    end,
})

local profile, revision = store:load()
profile = profile or { coins = 0 }
local ok, new_revision = store:save(profile)
```

`load()` возвращает `payload, revision, slot`; если оба файла отсутствуют или не проходят проверку — `nil, 0, nil`. При равных ревизиях приоритет у первого слота. `save(payload)` возвращает `true, revision, slot` либо `false, reason`: `invalid_payload`, `write_failed`, `verify_failed` или `revision_limit`. Для проверки текущего состояния журнала используйте `store:committed()`.

Структурное сравнение по умолчанию ограничивает глубину 64 уровнями и 100000 таблицами; для более крупных payload можно задать `equals`. Модуль не задаёт схему, миграции, значения по умолчанию или стратегию бэкапа. Он проверяет ошибку записи и некорректное чтение обратно; он не является криптографической защитой и не обнаруживает последующую порчу валидного payload без пользовательского валидатора.
