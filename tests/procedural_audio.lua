local audio = require "visual_core.procedural_audio"

local function u16(data, offset)
    local low, high = data:byte(offset, offset + 1)
    return low + high * 256
end

local function u32(data, offset)
    local b1, b2, b3, b4 = data:byte(offset, offset + 3)
    return b1 + b2 * 256 + b3 * 65536 + b4 * 16777216
end

local options = {
    duration = 0.1,
    sample_rate = 8000,
    frequency = 440,
    waveform = "sine",
    seed = 42,
    attack = 0.01,
    decay = 0,
    sustain = 1,
    release = 0,
}
local wav, info = audio.generate(options)
local repeated, repeated_info = audio.generate(options)
assert(wav == repeated and info.bytes == repeated_info.bytes, "synthesis must be deterministic")
assert(wav:sub(1, 4) == "RIFF" and wav:sub(9, 12) == "WAVE")
assert(wav:sub(13, 16) == "fmt " and wav:sub(37, 40) == "data")
assert(u32(wav, 17) == 16 and u16(wav, 21) == 1, "WAV must contain PCM format data")
assert(u16(wav, 23) == 1 and u32(wav, 25) == 8000)
assert(u16(wav, 33) == 2 and u16(wav, 35) == 16, "WAV must be mono 16-bit PCM")
assert(u32(wav, 5) == #wav - 8 and u32(wav, 41) == info.frame_count * 2)
assert(info.frame_count == 800 and info.duration == 0.1 and info.bytes == #wav)
assert(wav:byte(45) == 0 and wav:byte(46) == 0,
    "a positive attack must begin at zero amplitude")

local noise_a = audio.generate({
    duration = 0.05, sample_rate = 8000, waveform = "noise", seed = 7,
})
local noise_b = audio.generate({
    duration = 0.05, sample_rate = 8000, waveform = "noise", seed = 7,
})
local noise_c = audio.generate({
    duration = 0.05, sample_rate = 8000, waveform = "noise", seed = 8,
})
assert(noise_a == noise_b and noise_a ~= noise_c, "noise must be reproducible and seed-sensitive")
for _, waveform in ipairs({ "square", "triangle", "saw" }) do
    local clip = audio.generate({
        duration = 0.02, sample_rate = 8000, waveform = waveform, seed = 2,
    })
    assert(#clip == 44 + 160 * 2, waveform .. " produced an invalid PCM size")
end

assert(not pcall(audio.generate, { duration = 0 }))
assert(not pcall(audio.generate, { duration = 3 }))
assert(not pcall(audio.generate, { sample_rate = 7000 }))
assert(not pcall(audio.generate, { waveform = "unsupported" }))
assert(not pcall(audio.generate, {
    duration = 0.05, attack = 0.04, decay = 0.02, release = 0.01,
}))
assert(not pcall(audio.new_voice_limiter, 33))

local old_resource, old_sound = resource, sound
local created_path, created_data
resource = {
    create_sound_data = function(path, options)
        created_path, created_data = path, options.data
        return "resource:" .. path
    end,
}
local resource_hash, resource_info = audio.create_sound("/runtime/test.wavc", options)
assert(resource_hash == "resource:/runtime/test.wavc" and created_path == "/runtime/test.wavc")
assert(created_data:sub(1, 4) == "RIFF" and resource_info.frame_count == 800)
assert(not pcall(audio.create_sound, "relative.wavc", options))
assert(not pcall(audio.create_sound, "/runtime/../test.wavc", options))

local callbacks, next_id = {}, 0
sound = {
    play = function(url, properties, complete)
        next_id = next_id + 1
        callbacks[next_id] = { url = url, properties = properties, complete = complete }
        return next_id
    end,
    stop = function(url, properties)
        local voice = callbacks[properties.play_id]
        assert(voice and voice.url == url)
        voice.complete(nil, "sound_stopped", { play_id = properties.play_id }, url)
    end,
}
local limiter = audio.new_voice_limiter(2)
local completed = 0
local first, first_ok = audio.play(limiter, "#sound", { gain = 0.5 }, function()
    completed = completed + 1
end)
local second, second_ok = audio.play(limiter, "#sound")
assert(first_ok and second_ok and limiter.count == 2)
local rejected, rejected_ok, reason = audio.play(limiter, "#sound")
assert(rejected == nil and not rejected_ok and reason == "voice_limit")
callbacks[first].complete(nil, "sound_done", { play_id = first }, "#sound")
assert(limiter.count == 1 and completed == 1)
local third, third_ok = audio.play(limiter, "#sound")
assert(third_ok and limiter.count == 2)
assert(audio.stop(limiter, "#sound", second) and limiter.count == 1)
audio.stop_all(limiter)
assert(limiter.count == 0)
assert(not audio.stop(limiter, "#sound", second))
resource, sound = old_resource, old_sound

print("Procedural audio tests passed")
