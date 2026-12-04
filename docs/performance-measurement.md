# Замеры времени кадра

`visual_core.frame_metrics` хранит скользящее окно значений `dt` из Defold `update(self, dt)` и по запросу считает mean, FPS, P50/P95/P99, максимум и число интервалов выше заданного бюджета. Сбор одного значения имеет ограниченную стоимость; сортировка выполняется только в `snapshot`, поэтому снимайте метрики редко.

```lua
local Metrics = require "visual_core.frame_metrics"

function init(self)
    self.metrics = Metrics.new(240)
    self.report_elapsed = 0
end

function update(self, dt)
    Metrics.push(self.metrics, dt)
    self.report_elapsed = self.report_elapsed + dt
    if self.report_elapsed >= 1 then
        local result = Metrics.snapshot(self.metrics, 1000 / 60)
        print(string.format(
            "FRAME_METRICS,count=%d,mean_ms=%.3f,p50_ms=%.3f,p95_ms=%.3f,p99_ms=%.3f,max_ms=%.3f,over_budget=%d",
            result.count, result.mean_ms, result.p50_ms, result.p95_ms,
            result.p99_ms, result.max_ms, result.over_budget))
        self.report_elapsed = self.report_elapsed - 1
    end
end
```

Эти значения — интервалы между вызовами `update`; они не изолируют CPU-время библиотеки и не измеряют GPU. Поле `fps` — обратная величина среднего интервала, а не гарантированная частота дисплея.

## Сравнение изменений

1. Соберите baseline и новую ревизию с одинаковым Defold, режимом сборки, устройством, разрешением, сценой, профилем качества и набором объектов.
2. Запишите полный commit SHA библиотеки, модель устройства, версию ОС/Defold, разрешение, частоту экрана и параметры сцены.
3. После загрузки сцены дайте ей прогреться 10 секунд; затем собирайте окно на 60 секунд без отладчика и отдельно с включённым профилированием, если оно требуется.
4. Повторите каждый прогон три раза. Сравните P50/P95/P99 и `over_budget`, не только среднее значение. Сохраните исходные строки лога вместе с SHA.
5. Если менялся конкретный модуль, сравнивайте сцену с ним и без него на том же устройстве. Проверьте отдельно WASM и Android ARM64, если они входят в целевые платформы проекта.

Каталог CI проверяет компиляцию, функциональность и изображения в Chromium. Эти результаты не являются измерениями Android FPS, памяти или нагрева. Порог приемлемой производительности задаётся каждой игрой на её целевых устройствах.
