GAME_SIZE = table.vectorize2(state.WindowSize)
function drawWidget()
    local widgetData = {
        size = vctr2(GAME_SIZE.x) / vector.New(8, 17),
        side = 'left',
        yPos = 36,
        topLeftBound = vctr2(0),
        bottomRightBound = vctr2(0),
        dragging = false,
        dragPos = vctr2(-1000),
    }

    local rounding = 10

    cache.load('widgetData', widgetData)

    local ctx = imgui.GetForegroundDrawList()

    widgetData.topLeftBound =
        vector.New(widgetData.side == 'left' and -rounding or GAME_SIZE.x - widgetData.size.x, widgetData.yPos)
    widgetData.bottomRightBound = vector.New(
        widgetData.side == 'left' and widgetData.size.x or GAME_SIZE.x + rounding,
        widgetData.yPos + widgetData.size.y
    )

    ctx.AddRectFilled(widgetData.topLeftBound, widgetData.bottomRightBound, color.int.oWhiteMask * 150, rounding)
    ctx.AddRect(
        widgetData.topLeftBound,
        widgetData.bottomRightBound,
        color.int.oWhiteMask * 50 + color.int.alphaMask * 205,
        rounding,
        0,
        5
    )

    local activeTimeText = formatTime(times[metadata.song][metadata.diff].active, 'hh:mm:ss')
    local idleTimeText = 'Idle: ' .. formatTime(times[metadata.song][metadata.diff].idle, 'hh:mm:ss')

    local largeFontSize = 62 * GAME_SIZE.x / 1920
    local smallFontSize = 22 * GAME_SIZE.x / 1920

    ctx.AddText(
        imgui.GetFont(),
        largeFontSize,
        widgetData.side == 'left' and widgetData.topLeftBound + vector.New(20, 10)
            or widgetData.bottomRightBound
                - vector.New(15 + imgui.CalcTextSize(activeTimeText).x * 4, widgetData.size.y - 10),
        color.int.white,
        activeTimeText
    )
    ctx.AddText(
        imgui.GetFont(),
        smallFontSize,
        widgetData.side == 'left' and widgetData.topLeftBound + vector.New(20, 6 + largeFontSize)
            or widgetData.bottomRightBound
                - vector.New(15 + imgui.CalcTextSize(idleTimeText).x * 1.5, widgetData.size.y - (6 + largeFontSize)),
        color.int.white,
        idleTimeText
    )

    if
        imgui.IsMouseClicked('Left')
        and imgui.IsMouseHoveringRect(widgetData.topLeftBound, widgetData.bottomRightBound, false)
    then
        widgetData.dragging = true
        widgetData.dragPos = imgui.GetMousePos() - vector.New(0, widgetData.yPos)
    end
    if not imgui.IsMouseDown('Left') then
        widgetData.dragging = false
        widgetData.dragPos = vctr2(-1000)
    end

    if widgetData.dragging then handleWidgetDragging(widgetData) end

    cache.save('widgetData', widgetData)
end

function handleWidgetDragging(widgetData)
    if not imgui.IsMouseDragging('Left') then return end
    widgetData.yPos = math.clamp(imgui.GetMousePos().y - widgetData.dragPos.y, 36, GAME_SIZE.y - widgetData.size.y - 50)
    if imgui.GetMousePos().x < GAME_SIZE.x / 2 then
        widgetData.side = 'left'
    else
        widgetData.side = 'right'
    end
end
