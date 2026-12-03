-- Deterministic PCM effect synthesis and bounded Defold sound playback.
local random = require "visual_core.random"

local M = {}
local TWO_PI = math.pi * 2
local MAX_VOICES = 32
local MAX_DURATION = 2
local MAX_SAMPLE_RATE = 48000
local MAX_FRAMES = MAX_DURATION * MAX_SAMPLE_RATE

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function number(value, name, minimum, maximum)
    assert(finite(value) and value >= minimum and value <= maximum, name .. " is out of range")
    return value
end

local function integer(value, name, minimum, maximum)
    number(value, name, minimum, maximum)
    assert(value == math.floor(value), name .. " must be an integer")
    return value
end

local function u16(value)
    return string.char(value % 256, math.floor(value / 256) % 256)
end

local function u32(value)
    return string.char(value % 256, math.floor(value / 256) % 256,
        math.floor(value / 65536) % 256, math.floor(value / 16777216) % 256)
end

local function sample_value(waveform, phase, noise)
    if waveform == "noise" then return noise end
    local cycle = phase % TWO_PI
    if waveform == "sine" then return math.sin(phase) end
    if waveform == "square" then return cycle < math.pi and 1 or -1 end
    if waveform == "saw" then return cycle / math.pi - 1 end
    return 1 - 4 * math.abs(cycle / TWO_PI - 0.5)
end

local function envelope(time, duration, attack, decay, sustain, release)
    if attack > 0 and time < attack then
        return time / attack
    end
    if decay > 0 and time < attack + decay then
        return 1 + (sustain - 1) * (time - attack) / decay
    end
    local release_start = duration - release
    if time < release_start or release == 0 then return sustain end
    return sustain * math.max(0, (duration - time) / release)
end

function M.generate(options)
    if options == nil then options = {} end
    assert(type(options) == "table", "options must be a table")

    local duration = number(options.duration == nil and 0.25 or options.duration,
        "duration", 0.01, MAX_DURATION)
    local sample_rate = integer(options.sample_rate == nil and 22050 or options.sample_rate,
        "sample_rate", 8000, MAX_SAMPLE_RATE)
    local waveform = options.waveform or "sine"
    assert(waveform == "sine" or waveform == "square" or waveform == "triangle"
        or waveform == "saw" or waveform == "noise", "unsupported waveform")

    local frequency = number(options.frequency == nil and 440 or options.frequency,
        "frequency", 1, sample_rate * 0.49)
    local end_frequency = number(options.end_frequency == nil and frequency or options.end_frequency,
        "end_frequency", 1, sample_rate * 0.49)
    local gain = number(options.gain == nil and 0.5 or options.gain, "gain", 0, 1)
    local sustain = number(options.sustain == nil and 0.7 or options.sustain, "sustain", 0, 1)

    local frame_count = math.floor(duration * sample_rate + 0.5)
    assert(frame_count >= 1 and frame_count <= MAX_FRAMES, "sample count is out of range")
    local actual_duration = frame_count / sample_rate
    local attack = number(options.attack == nil and math.min(0.005, actual_duration * 0.1)
        or options.attack, "attack", 0, actual_duration)
    local decay = number(options.decay == nil and math.min(0.02, actual_duration * 0.2)
        or options.decay, "decay", 0, actual_duration)
    local release = number(options.release == nil and math.min(0.03, actual_duration * 0.3)
        or options.release, "release", 0, actual_duration)
    assert(attack + decay + release <= actual_duration, "envelope stages exceed duration")

    local seed = options.seed == nil and 1 or options.seed
    assert(finite(seed), "seed must be finite")
    local stream = options.stream == nil and waveform or options.stream
    assert(type(stream) == "string" or type(stream) == "number" or type(stream) == "boolean",
        "stream must be a string, number, or boolean")

    local root = random.new(seed):fork("procedural_audio:" .. tostring(stream))
    local phase = root:fork("phase"):float(0, TWO_PI)
    local noise_rng = root:fork("noise")
    local bytes_per_sample = 2
    local pcm_size = frame_count * bytes_per_sample
    local chunks, chunk, chunk_count = {}, {}, 0

    for index = 0, frame_count - 1 do
        local time = index / sample_rate
        local progress = frame_count <= 1 and 0 or index / (frame_count - 1)
        local hz = frequency + (end_frequency - frequency) * progress
        local noise = waveform == "noise" and noise_rng:float(-1, 1) or 0
        local value = sample_value(waveform, phase, noise)
        value = math.max(-1, math.min(1, value * gain
            * envelope(time, actual_duration, attack, decay, sustain, release)))
        local pcm = value < 0 and math.floor(value * 32768 + 0.5)
            or math.floor(value * 32767 + 0.5)
        if pcm < 0 then pcm = pcm + 65536 end
        chunk_count = chunk_count + 1
        chunk[chunk_count] = string.char(pcm % 256, math.floor(pcm / 256))
        if chunk_count == 1024 then
            chunks[#chunks + 1] = table.concat(chunk)
            chunk, chunk_count = {}, 0
        end
        phase = phase + TWO_PI * hz / sample_rate
    end
    if chunk_count > 0 then chunks[#chunks + 1] = table.concat(chunk) end
    local pcm_data = table.concat(chunks)
    local header = "RIFF" .. u32(36 + pcm_size) .. "WAVEfmt " .. u32(16)
        .. u16(1) .. u16(1) .. u32(sample_rate) .. u32(sample_rate * bytes_per_sample)
        .. u16(bytes_per_sample) .. u16(16) .. "data" .. u32(pcm_size)
    local wav = header .. pcm_data

    return wav, {
        duration = actual_duration,
        sample_rate = sample_rate,
        frame_count = frame_count,
        channels = 1,
        bits_per_sample = 16,
        bytes = #wav,
    }
end

-- Create a unique in-memory .wavc resource from a generated PCM clip.
function M.create_sound(path, options)
    assert(type(path) == "string" and path:sub(1, 1) == "/"
        and path:sub(-5) == ".wavc" and not path:find("..", 1, true),
        "path must be a unique absolute .wavc resource path")
    local wav, info = M.generate(options)
    local path_hash = resource.create_sound_data(path, { data = wav })
    return path_hash, info
end

function M.new_voice_limiter(max_voices)
    max_voices = max_voices == nil and 8 or max_voices
    integer(max_voices, "max_voices", 1, MAX_VOICES)
    return { limit = max_voices, count = 0, voices = {} }
end

local function forget_voice(state, sound_url, play_id)
    local voices = state.voices[sound_url]
    if not voices or not voices[play_id] then return false end
    voices[play_id] = nil
    state.count = state.count - 1
    if next(voices) == nil then state.voices[sound_url] = nil end
    return true
end

function M.play(limiter, sound_url, properties, on_complete)
    assert(type(limiter) == "table" and type(limiter.voices) == "table",
        "limiter must be created with new_voice_limiter")
    assert(sound_url ~= nil, "sound_url is required")
    if limiter.count >= limiter.limit then return nil, false, "voice_limit" end
    assert(type(sound) == "table" and type(sound.play) == "function",
        "Defold sound API is unavailable")

    local play_id
    local function completed(self, message_id, message, sender)
        local completed_id = message and message.play_id or play_id
        if completed_id ~= nil then forget_voice(limiter, sound_url, completed_id) end
        if on_complete then on_complete(self, message_id, message, sender) end
    end

    play_id = sound.play(sound_url, properties, completed)
    assert(type(play_id) == "number", "sound.play did not return a play id")
    local voices = limiter.voices[sound_url]
    if not voices then
        voices = {}
        limiter.voices[sound_url] = voices
    end
    voices[play_id] = true
    limiter.count = limiter.count + 1
    return play_id, true
end

function M.stop(limiter, sound_url, play_id)
    assert(type(limiter) == "table" and type(limiter.voices) == "table",
        "limiter must be created with new_voice_limiter")
    local voices = limiter.voices[sound_url]
    if not voices or not voices[play_id] then return false end
    assert(type(sound) == "table" and type(sound.stop) == "function",
        "Defold sound API is unavailable")
    sound.stop(sound_url, { play_id = play_id })
    return true
end

function M.stop_all(limiter)
    assert(type(limiter) == "table" and type(limiter.voices) == "table",
        "limiter must be created with new_voice_limiter")
    local active = {}
    for sound_url, voices in pairs(limiter.voices) do
        for play_id in pairs(voices) do
            active[#active + 1] = { sound_url, play_id }
        end
    end
    for index = 1, #active do
        M.stop(limiter, active[index][1], active[index][2])
    end
end

return M
