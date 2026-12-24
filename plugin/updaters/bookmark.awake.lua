listen(function(action, type, fromLua)
    if
        fromLua
        and type == history_type.Silent
        and (tonumber(action.Type) == action_type.EditBookmark or tonumber(action.Type) == action_type.AddBookmark)
    then -- Prevent infinite loop via bookmark action
        return
    end

    lastActive = state.UnixTime -- Changes time type to "active"

    -- Upsert bookmark
    if not dataBookmark then
        local bm = utils.CreateBookmark(-10000, table.stringify(data.times[metadata.song][metadata.diff]))
        actions.PerformSilently(utils.CreateEditorAction(action_type.AddBookmark, bm))
        dataBookmark = bm
    else
        actions.PerformSilently(
            utils.CreateEditorAction(
                action_type.EditBookmark,
                dataBookmark,
                table.stringify(data.times[metadata.song][metadata.diff])
            )
        )
    end
end)

for _, bm in ipairs(map.Bookmarks) do
    if bm.StartTime == -10000 then
        dataBookmark = bm
        break
    end
end

if dataBookmark then
    local givenMapTimes = table.parse(dataBookmark.Note)
    for k, v in pairs(givenMapTimes) do
        if tonumber(v) then givenMapTimes[k] = tonumber(v) end
    end

    if data.times[metadata.song][metadata.diff].active == 0 then
        data.times[metadata.song][metadata.diff] = givenMapTimes
    end
end
