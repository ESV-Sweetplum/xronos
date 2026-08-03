metadata = {
    song = '',
    diff = '',
}

local mapStr = map.ToString()
local nestingValue = 1
local difficultyStartIdx = mapStr:len()

for i = mapStr:len() - 1, 1, -1 do
    local char = mapStr:charAt(i)
    if char == ']' then nestingValue = nestingValue + 1 end
    if char == '[' then nestingValue = nestingValue - 1 end
    if nestingValue == 0 then
        difficultyStartIdx = i
        break
    end
end

metadata.song = mapStr:sub(1, difficultyStartIdx - 2)
metadata.diff = mapStr:sub(difficultyStartIdx + 1, -2)

times = read() or {}
if not times[metadata.song] then times[metadata.song] = {} end
if not times[metadata.song][metadata.diff] then
    times[metadata.song][metadata.diff] = {
        version = 1,
        idle = 0,
        active = 0,
    }
    write(times)
end

lastActive = state.UnixTime

if not truthy(map.Bookmarks) then
    actions.AddBookmark(utils.CreateBookmark(-10000, table.stringify(times[metadata.song][metadata.diff])))
end

listen(function(action, type, fromLua)
    if fromLua and type == history_type.Silent and tonumber(action.Type) == action_type.EditBookmark then return end

    lastActive = state.UnixTime
    actions.PerformSilently(
        utils.CreateEditorAction(
            action_type.EditBookmark,
            dataBookmark,
            table.stringify(times[metadata.song][metadata.diff])
        )
    )
end)

for _, bm in ipairs(map.Bookmarks) do
    if bm.StartTime == -10000 then
        dataBookmark = bm
        break
    end
end
