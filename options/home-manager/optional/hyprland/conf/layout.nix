{
  wayland.windowManager.hyprland.extraLuaFiles = {
    "lua.layout" = {
      autoLoad = true;
      content = ''
        hl.config({
            dwindle = {
                preserve_split = true,
            },

            master = {
                mfact = 0.5,
            },

            scrolling = {
                direction = "right",
            },
        })

        local function get_grid_cell(area, col, row, cols, rows)
            local cell_w = area.w / cols
            local cell_h = area.h / rows
            return {
                x = area.x + (col - 1) * cell_w,
                y = area.y + (row - 1) * cell_h,
                w = cell_w,
                h = cell_h,
            }
        end

        hl.layout.register("custom_grid", {
            recalculate = function(ctx)
                local n = #ctx.targets
                if n == 0 then
                    return
                end

                local cols = math.ceil(math.sqrt(n))
                local rows = math.ceil(n / cols)

                for i = 1, n do
                    local col = ((i - 1) % cols) + 1
                    local row = math.floor((i - 1) / cols) + 1
                    ctx.targets[i]:place(get_grid_cell(ctx.area, col, row, cols, rows))
                end
            end,
        })

      '';
    };
  };
}
