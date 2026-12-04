local M = {}
local MAX_VOICES = 64

local function finite(value)
    return type(value) == "number" and value == value
        and value > -math.huge and value < math.huge
end

function M.new(backend, capacity)
    assert(type(backend) == "table" and type(backend.play) == "function"
        and type(backend.stop) == "function", "audio_voices.new expects play and stop functions")
    assert(finite(capacity) and capacity >= 0 and capacity <= MAX_VOICES
        and capacity % 1 == 0, "capacity must be an integer from 0 to 64")

    local state = { backend = backend, capacity = capacity, voices = {} }
    for i = 1, capacity do state.voices[i] = {} end
    return state
end

local function validate(state)
    assert(type(state) == "table" and type(state.backend) == "table"
        and type(state.voices) == "table", "invalid audio voice pool")
end

local function clear(voice)
    voice.id, voice.url, voice.priority, voice.started = nil, nil, nil, nil
end

function M.finish(state, play_id)
    validate(state)
    if play_id == nil then return false end
    for _, voice in ipairs(state.voices) do
        if voice.id == play_id then
            clear(voice)
            return true
        end
    end
    return false
end

function M.play(state, url, priority, properties)
    validate(state)
    assert(url ~= nil, "sound URL is required")
    assert(finite(priority), "priority must be finite")
    assert(properties == nil or type(properties) == "table",
        "sound properties must be a table")

    local chosen
    for _, voice in ipairs(state.voices) do
        if voice.id == nil then
            chosen = voice
            break
        end
        if not chosen or voice.priority < chosen.priority
            or (voice.priority == chosen.priority and voice.started < chosen.started) then
            chosen = voice
        end
    end

    if not chosen then return false, "capacity" end
    local evicted_id = chosen.id
    if evicted_id ~= nil then
        if chosen.priority >= priority then return false, "priority" end
        local ok, err = pcall(state.backend.stop, chosen.url, { play_id = evicted_id })
        if not ok then return false, err end
        clear(chosen)
    end

    local sound_properties = {}
    for key, value in pairs(properties or {}) do sound_properties[key] = value end
    local on_complete = function(_, _, message)
        if type(message) == "table" then M.finish(state, message.play_id) end
    end
    local ok, play_id = pcall(state.backend.play, url, sound_properties, on_complete)
    if not ok then return false, play_id end
    if play_id == nil then return false, "backend_play_failed" end

    state.sequence = (state.sequence or 0) + 1
    chosen.id, chosen.url = play_id, url
    chosen.priority, chosen.started = priority, state.sequence
    return true, play_id, evicted_id
end

function M.stop_all(state)
    validate(state)
    local stopped, failed = 0, 0
    for _, voice in ipairs(state.voices) do
        if voice.id ~= nil then
            local ok = pcall(state.backend.stop, voice.url, { play_id = voice.id })
            if ok then
                clear(voice)
                stopped = stopped + 1
            else
                failed = failed + 1
            end
        end
    end
    return stopped, failed
end

function M.active(state)
    validate(state)
    local count = 0
    for _, voice in ipairs(state.voices) do
        if voice.id ~= nil then count = count + 1 end
    end
    return count, state.capacity
end

return M
