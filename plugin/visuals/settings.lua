function drawSettings()
    local tabSpace = 20
    local s = cache.get('Settings.Search', '')
    local sortMode = cache.get('Settings.SortMode', 1)

    local sortTypes = {
        'Default',
        'Time',
        'Active %',
    }

    imgui.StyleColorsDark()
    imgui.PushStyleVar(imgui_style_var.WindowRounding, 0)
    imgui.PushStyleVar(imgui_style_var.WindowBorderSize, 0)

    local _, open = imgui.Begin('Settings', true)
    imgui.BeginTabBar('xronos.Settings.Tabs')
    if imgui.BeginTabItem('General') then
        _, data.config.activeTimeout = imgui.InputInt('Active Timeout', data.config.activeTimeout)
        if imgui.IsItemHovered() then
            if imgui.BeginItemTooltip() then
                imgui.PushTextWrapPos(250)
                imgui.Text(
                    'The amount of seconds after a significant editor action (like placing a note or adding a timing line) before your activity is considered as "idle".'
                )
                imgui.PopTextWrapPos()
                imgui.EndTooltip()
            end
        end
        _, data.config.initialTimeout = imgui.InputInt('Initial Timeout', data.config.initialTimeout)
        if imgui.IsItemHovered() then
            if imgui.BeginItemTooltip() then
                imgui.PushTextWrapPos(250)
                imgui.Text(
                    'The amount of seconds after entering your map before your activity is considered as "idle".'
                )
                imgui.PopTextWrapPos()
                imgui.EndTooltip()
            end
        end
        imgui.EndTabItem()
    end

    local dim = imgui.GetWindowSize()

    if imgui.BeginTabItem('Stats') then
        imgui.TextColored(
            color.vctr.red,
            'Note that sorting is currently not cached and done every frame.\nTherefore, the sort feature will be quite laggy.'
        )
        local displayTimes = data.times
        if sortMode == 2 then
            displayTimes = sortDictByValue(data.times, function(a, b)
                local timeA = table.reduce(table.values(a), function(ac, c) return ac + c.active + c.idle end, 0)
                local timeB = table.reduce(table.values(b), function(ac, c) return ac + c.active + c.idle end, 0)
                return timeA > timeB
            end)
        end
        if sortMode == 3 then
            displayTimes = sortDictByValue(data.times, function(a, b, ka, kb)
                local percentA = table.reduce(
                    table.values(a),
                    function(ac, c, idx) return (ac * (idx - 1) + c.active / (c.active + c.idle)) / idx end,
                    0
                )
                local percentB = table.reduce(
                    table.values(b),
                    function(ac, c, idx) return (ac * (idx - 1) + c.active / (c.active + c.idle)) / idx end,
                    0
                )
                if math.abs(percentA - percentB) < 1e-5 then return ka < kb end
                return percentA > percentB
            end)
        end

        imgui.SetNextItemWidth(dim.x / 2 - imgui.CalcTextSize('Search').x / 2)
        _, s = imgui.InputText('Search', s, 4096)
        imgui.SameLine()
        imgui.SetNextItemWidth(dim.x / 4 - imgui.CalcTextSize('Sort').x / 2)
        if imgui.BeginCombo('Sort', sortTypes[sortMode]) then
            for idx, v in ipairs(sortTypes) do
                if imgui.Selectable(v .. '##sort') then sortMode = idx end
            end
            imgui.EndCombo()
        end

        for song, songData in pairs(displayTimes) do
            local totalTime = table.reduce(table.values(songData), function(a, c) return a + c.active + c.idle end, 0)
            local statOfInterest = sortMode == 3
                    and math.round(
                        table.reduce(
                            table.values(songData),
                            function(a, c, idx) return (a * (idx - 1) + c.active / (c.active + c.idle)) / idx end,
                            0
                        ) * 100,
                        2
                    ) .. '%'
                or formatTime(
                    table.reduce(table.values(songData), function(a, c) return a + c.active + c.idle end, 0),
                    'hh:mm:ss'
                )

            if
                song:lower():find(s:lower())
                or table.some(table.keys(songData), function(e) return truthy(e:lower():find(s:lower())) end)
            then
                local h = imgui.CollapsingHeader(song .. ': ' .. statOfInterest .. '###' .. song)
                if imgui.IsItemClicked('Right') then
                    data.times[song] = nil
                    initialize()
                elseif h then
                    for diffName, diffData in pairs(songData) do
                        local diffTime = diffData.active + diffData.idle
                        imgui.SetCursorPosX(imgui.GetCursorPosX() + tabSpace)
                        if
                            imgui.CollapsingHeader(
                                '['
                                    .. diffName
                                    .. ']: '
                                    .. formatTime(diffTime, 'hh:mm:ss')
                                    .. '###'
                                    .. diffName
                                    .. '.'
                                    .. song
                            )
                        then
                            imgui.SetCursorPosX(imgui.GetCursorPosX() + tabSpace)
                            imgui.Text('Active: ' .. formatTime(diffData.active, 'hh:mm:ss'))
                            imgui.SetCursorPosX(imgui.GetCursorPosX() + tabSpace)
                            imgui.Text('Idle: ' .. formatTime(diffData.idle, 'hh:mm:ss'))
                            imgui.SetCursorPosX(imgui.GetCursorPosX() + tabSpace)
                            imgui.Text(
                                'Active Percentage: '
                                    .. math.round(100 * (diffData.active / (diffData.active + diffData.idle)), 2)
                                    .. '%%'
                            )
                        end
                    end
                end
            end
        end
        imgui.EndTabItem()
    end

    imgui.EndTabBar()
    imgui.End()
    if not open then OPENED_SETTINGS = false end

    cache.set('Settings.Search', s)
    cache.set('Settings.SortMode', sortMode)
end

function sortDictByValue(dict, fn)
    local keys = {}
    local values = {}
    local arr = {}
    local i = 1
    for k, v in pairs(dict) do
        table.insert(keys, k)
        table.insert(values, v)
        table.insert(arr, i)
        i = i + 1
    end

    local outDict = {}
    for _, idx in ipairs(sort(arr, function(a, b) return fn(values[a], values[b], keys[a], keys[b]) end)) do
        outDict[keys[idx]] = values[idx]
    end

    return outDict
end
