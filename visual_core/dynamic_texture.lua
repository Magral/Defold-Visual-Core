-- Safe lifecycle for Defold dynamic GUI textures.
-- The caller owns pixel buffers; revisions avoid redundant GPU uploads without retaining them.
local M = {}

local function integer(value, low, high)
    return type(value) == "number" and value == value and value % 1 == 0
        and value >= low and value <= high
end

function M.new(name, width, height, options)
    assert(type(name) == "string" and name ~= "", "texture name is required")
    assert(integer(width, 1, 4096) and integer(height, 1, 4096),
        "texture dimensions must be integers in 1..4096")
    options = options or {}
    assert(type(options) == "table", "dynamic texture options must be a table")
    local flip_vertically = options.flip_vertically
    if flip_vertically == nil then flip_vertically = true end
    assert(type(flip_vertically) == "boolean", "flip_vertically must be a boolean")
    return {
        name = name,
        width = width,
        height = height,
        format = "rgba",
        flip_vertically = flip_vertically,
        ready = false,
        revision = nil,
    }
end

function M.upload(state, rgba, revision, force)
    assert(type(state) == "table" and type(state.name) == "string",
        "invalid dynamic texture state")
    assert(type(rgba) == "string" and #rgba == state.width * state.height * 4,
        "dynamic texture RGBA byte count does not match its dimensions")
    if state.ready and revision ~= nil and state.revision == revision and not force then
        return false
    end
    assert(type(gui) == "table", "Defold GUI API is unavailable")
    local upload = state.ready and gui.set_texture_data or gui.new_texture
    assert(type(upload) == "function", "required Defold dynamic texture function is unavailable")
    local ready = upload(state.name, state.width, state.height, state.format, rgba, state.flip_vertically)
    if ready then
        state.ready = true
        state.revision = revision
        return true
    end
    return false
end

-- Mark the content stale without forgetting that the GPU texture already exists.
-- The next upload must therefore update it rather than create a duplicate name.
function M.invalidate(state)
    assert(type(state) == "table", "invalid dynamic texture state")
    state.revision = nil
end

function M.is_ready(state)
    return type(state) == "table" and state.ready == true
end

return M
