GAME_SIZE = table.vectorize2(state.WindowSize)
OPENED_SETTINGS = false
function drawWidget()
    local widgetData = {
        side = 'left',
        yPos = 36,
        dragging = false,
        dragPos = vctr2(-1000),
    }

    cache.load('widgetData', widgetData)

    local activeTimeText = formatTime(data.times[metadata.song][metadata.diff].active, 'hh:mm:ss')
    local idleTimeText = 'Idle: ' .. formatTime(data.times[metadata.song][metadata.diff].idle, 'hh:mm:ss')
    local activePercentText = ' ('
        .. math.round(
            data.times[metadata.song][metadata.diff].active
                / (data.times[metadata.song][metadata.diff].active + data.times[metadata.song][metadata.diff].idle)
                * 100
        )
        .. '%% Active)'

    local largeFontSize = 62 * GAME_SIZE.x / 1920
    local smallFontSize = 22 * GAME_SIZE.x / 1920

    imgui.PushStyleVar(imgui_style_var.WindowRounding, 10)
    imgui.PushStyleVar(imgui_style_var.WindowPadding, vector.New(20, 10))
    imgui.PushStyleVar(imgui_style_var.WindowBorderSize, 5)
    imgui.PushStyleColor(imgui_col.WindowBg, color.int.oWhiteMask * 150)
    imgui.PushStyleColor(imgui_col.Border, color.int.oWhiteMask * 50 + color.int.alphaMask * 205)
    imgui.PushStyleColor(imgui_col.Separator, color.int.oWhiteMask * 200)
    imgui.Begin('Widget', false, 64 + 43 + 4)
    imgui.SetWindowPos(vector.New(-10, widgetData.yPos))

    imgui.SetWindowFontScale(largeFontSize / 16)

    if data.items.Active then
        imgui.Text(activeTimeText)
        imgui.SetCursorPosY(imgui.GetCursorPosY() - largeFontSize * 0.1)
    end

    imgui.SetWindowFontScale(smallFontSize / 16)

    if data.items.Idle then imgui.Text(idleTimeText .. (data.items.ActivePercent and activePercentText or '')) end

    if data.items.SessionLength then
        local ms = state.UnixTime - data.times[metadata.song][metadata.diff].lastOpened
        imgui.Text('Session Length: ' .. formatTime(math.floor(ms / 1000), 'hh:mm:ss'))
    end

    if (data.items.Idle or data.items.SessionLength) and (data.items.CurrentTime or data.items.SessionStart) then
        imgui.Dummy(vctr2(0))
        imgui.Separator()
        imgui.Dummy(vctr2(0))
    end

    imgui.SetWindowFontScale(smallFontSize / 20)

    if data.items.CurrentTime then
        local t = (math.floor(state.UnixTime / 1000) + data.config.timezone * 3600) % 86400
        imgui.Text('Current Time: ' .. formatTime(t, 'h:mm:ss'))
    end

    if data.items.SessionStart then
        local t = (math.floor(data.times[metadata.song][metadata.diff].lastOpened / 1000) + data.config.timezone * 3600)
            % 86400
        imgui.Text('Started At: ' .. formatTime(t, 'h:mm:ss'))
    end

    imgui.SetWindowFontScale(1)

    if imgui.IsMouseClicked('Left') and imgui.IsWindowHovered() then
        widgetData.dragging = true
        widgetData.dragPos = imgui.GetMousePos() - vector.New(0, widgetData.yPos)
    end
    if not imgui.IsMouseDown('Left') then
        widgetData.dragging = false
        widgetData.dragPos = vctr2(-1000)
    end
    if widgetData.dragging then handleWidgetDragging(widgetData, imgui.GetWindowSize().y) end

    cache.save('widgetData', widgetData)

    if imgui.IsMouseClicked('Right') and imgui.IsWindowHovered() then imgui.OpenPopup('ContextMenu') end

    if imgui.IsPopupOpen('ContextMenu') then showContextMenu() end

    if data.items.Active then imgui.Dummy(vctr2(5)) end
    imgui.End()
end

function handleWidgetDragging(widgetData, h)
    if not imgui.IsMouseDragging('Left') then return end
    widgetData.yPos = math.clamp(imgui.GetMousePos().y - widgetData.dragPos.y, 36, GAME_SIZE.y - h - 50)
    if imgui.GetMousePos().x < GAME_SIZE.x / 2 then
        widgetData.side = 'left'
    else
        widgetData.side = 'right'
    end
end
