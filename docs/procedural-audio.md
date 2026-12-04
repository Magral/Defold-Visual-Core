# Процедурный звук

Модуль procedural_audio генерирует короткие детерминированные WAV-эффекты на Lua и может создать из них runtime-ресурс Defold. Используйте его для вариаций ударов, шагов, сигналов интерфейса и простых синтезированных эффектов. Музыку и длинные записи лучше хранить как обычные аудиофайлы.

## Генерация WAV PCM

Функция generate(options) возвращает полные mono WAV-данные PCM 16-bit и таблицу метаданных. Доступны sine, square, triangle, saw и noise. Частоту можно линейно менять от frequency к end_frequency.

~~~lua
local audio = require "visual_core.procedural_audio"

local wav, info = audio.generate({
    duration = 0.18,
    sample_rate = 22050,
    waveform = "sine",
    frequency = 760,
    end_frequency = 180,
    attack = 0.004,
    decay = 0.025,
    sustain = 0.35,
    release = 0.04,
    gain = 0.7,
    seed = 418,
    stream = "impact",
})
-- wav содержит заголовок RIFF/WAVE PCM и звуковые сэмплы.
-- info содержит duration, sample_rate, frame_count, channels,
-- bits_per_sample и размер bytes.
~~~

Одинаковые параметры, seed и stream дают одинаковые байты. Независимые потоки random используются для начальной фазы и шума; вызов не расходует состояние других генераторов проекта. Для разделения эффектов задавайте собственную метку stream.

Огибающая ADSR принимает времена attack, decay и release в секундах и уровень sustain от 0 до 1. Сумма фаз не должна превышать duration. По умолчанию создаются короткие attack/decay/release. Поддерживаются частота 8–48 кГц, длительность 0.01–2 секунды и частота тона ниже 0.49 от sample_rate. Максимальный буфер содержит 96 000 mono-сэмплов, около 192 КБ PCM плюс заголовок.

## Создание ресурса и воспроизведение

Defold 1.14.1 поддерживает runtime-создание WAV PCM 16-bit через resource.create_sound_data. Путь ресурса должен быть уникальным и заканчиваться на .wavc. Для воспроизведения назначьте вернувшийся hash компоненту Sound, затем вызывайте стандартный sound.play.

~~~lua
local audio = require "visual_core.procedural_audio"
local sound_hash = audio.create_sound("/runtime/impact_418.wavc", {
    duration = 0.12,
    waveform = "noise",
    seed = 418,
    stream = "impact",
    attack = 0.001,
    release = 0.12,
})

go.set("#sound", "sound", sound_hash)
local limiter = audio.new_voice_limiter(8)
local play_id, started = audio.play(limiter, "#sound", { gain = 0.65 })
~~~

create_sound возвращает hash ресурса и те же метаданные, что generate. Создавайте ресурс при выборе или изменении варианта эффекта, а не каждый кадр. Созданные пути нельзя использовать повторно, пока ресурс зарегистрирован. Не освобождайте ресурс, пока компонент Sound или активный голос его использует.

## Ограничитель голосов

new_voice_limiter(max_voices) создаёт общий счётчик активных голосов. Значение по умолчанию — 8; допустимый диапазон — 1–32. Передавайте один limiter всем звукам, которые должны разделять лимит.

audio.play(limiter, sound_url, properties, on_complete) возвращает play_id и true при запуске. Когда лимит исчерпан, возвращает nil, false и строку voice_limit, не создавая новый голос. Модуль не вытесняет уже звучащие эффекты. Завершение и остановка через audio.stop автоматически освобождают место; обработчик on_complete получает стандартные параметры callback sound.play.

audio.stop(limiter, sound_url, play_id) останавливает один отслеживаемый голос. audio.stop_all(limiter) останавливает все голоса. Для точного учёта не запускайте звуки этих же компонентов в обход limiter. В Defold Sound component допускает до 32 голосов; лимит модуля не увеличивает это ограничение.

## Ограничения

Модуль синтезирует mono PCM и выдаёт полные WAV-данные; он не является потоковым синтезатором и не заменяет музыкальный движок. Генерируйте короткие клипы с ограниченными частотой и длительностью. Панораму и громкость при воспроизведении задавайте штатными параметрами sound.play.

Форма волны и WAV-кодировщик реализованы в библиотеке без сторонних аудиосэмплов и перенесённого кода. Интеграция использует официальные [Sound API](https://defold.com/ref/sound-lua/) и [Resource API](https://defold.com/ref/resource-lua/) Defold.
