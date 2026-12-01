local M = {}

local function non_negative(value)
    if type(value) ~= "number" or value ~= value then
        return 0
    end
    return math.max(0, value)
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
