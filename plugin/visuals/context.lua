temp = false
function showContextMenu()
    local w = imgui.CalcTextSize('UTC+00:00').x * 2
    imgui.PushStyleVar(imgui_style_var.WindowPadding, vctr2(10))
    imgui.BeginPopup('ContextMenu')
    if imgui.Selectable('Preferences') then OPENED_SETTINGS = not OPENED_SETTINGS end
    imgui.Separator()
    if imgui.BeginMenu('Show Widgets') then
        imgui.PushItemFlag(imgui_item_flags.AutoClosePopups, false)
        for key, label in pairs(COMPONENTS) do
            if not data.items.Idle and key == 'ActivePercent' then imgui.BeginDisabled() end
            if imgui.MenuItem(label, '', data.items[key]) then
                data.items[key] = not data.items[key]
                writeData()
            end
            if not data.items.Idle and key == 'ActivePercent' then imgui.EndDisabled() end
        end

        imgui.PopItemFlag()
        imgui.EndMenu()
    end
    imgui.SetNextWindowSize(vector.New(GAME_SIZE.y / 7, GAME_SIZE.y / 8))
    if imgui.BeginMenu('Set Timezone (' .. data.config.timezone .. ')') then
        imgui.PushItemFlag(imgui_item_flags.AutoClosePopups, true)

        for label, tz in pairs(TIMEZONES) do
            if imgui.MenuItem(label, '', tz == data.config.timezone) then
                data.config.timezone = tz
                writeData()
                print('s!', 'Successfully set current timezone to ' .. label .. '.')
                imgui.CloseCurrentPopup()
            end
        end
        imgui.PopItemFlag()
        imgui.EndMenu()
    end
    imgui.EndPopup()
end
