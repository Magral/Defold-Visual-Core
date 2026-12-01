local M = {}

local function finite(value)
    return type(value) == "number" and value == value and math.abs(value) < math.huge
end

local function non_negative(value)
    if type(value) ~= "number" or value ~= value then
        return 0
    end
    return math.max(0, value)
end

-- Fit a reference canvas into an available rectangle.
-- Returns scale_x, scale_y, offset_x, offset_y, rendered_width, rendered_height.
-- "contain" preserves all content, "cover" fills the rectangle, "stretch" scales axes independently.
function M.fit(reference_width, reference_height, available_width, available_height, mode)
    assert(finite(reference_width) and reference_width > 0
        and finite(reference_height) and reference_height > 0
        and finite(available_width) and available_width > 0
        and finite(available_height) and available_height > 0,
        "layout dimensions must be positive")
    mode = mode or "contain"
    if mode == "stretch" then
        local sx, sy = available_width / reference_width, available_height / reference_height
        return sx, sy, 0, 0, available_width, available_height
    end
    assert(mode == "contain" or mode == "cover", "unknown fit mode")
    local sx, sy = available_width / reference_width, available_height / reference_height
    local scale = mode == "cover" and math.max(sx, sy) or math.min(sx, sy)
    local width, height = reference_width * scale, reference_height * scale
    return scale, scale, (available_width - width) * 0.5,
        (available_height - height) * 0.5, width, height
end

function M.safe_bounds(window_width, window_height, scene_width, scene_height, area, margin_x, margin_y)
    margin_x = non_negative(margin_x)
    margin_y = non_negative(margin_y)

    if type(scene_width) ~= "number" or type(scene_height) ~= "number"
        or scene_width <= 0 or scene_height <= 0 then
        return 0, 0, 0, 0
    end

    if type(window_width) ~= "number" or type(window_height) ~= "number"
        or window_width <= 0 or window_height <= 0 or type(area) ~= "table" then
        return margin_x, math.max(margin_x, scene_width - margin_x),
            math.max(margin_y, scene_height - margin_y), margin_y
    end

    local scale_x = window_width / scene_width
    local scale_y = window_height / scene_height
    local left = margin_x + non_negative(area.inset_left) / scale_x
    local right = scene_width - margin_x - non_negative(area.inset_right) / scale_x
    local top = scene_height - margin_y - non_negative(area.inset_top) / scale_y
    local bottom = margin_y + non_negative(area.inset_bottom) / scale_y

    if right < left then
        left, right = scene_width * 0.5, scene_width * 0.5
    end
    if top < bottom then
        bottom, top = scene_height * 0.5, scene_height * 0.5
    end

    return left, right, top, bottom
end

return M
