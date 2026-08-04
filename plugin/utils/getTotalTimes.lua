function getTotalDiffTime(mapName, diffName)
    if not times[mapName] or not times[mapName][diffName] then return 0 end
    return times[mapName][diffName].idle + times[mapName][diffName].active
end

function getTotalMapTime(mapName)
    local mapTimes = times[mapName]
    if not (mapTimes and truthy(table.keys(mapTimes))) then return 0 end
    local time = 0

    for k, _ in pairs(times[mapName]) do
        time = time + getTotalDiffTime(mapName, k)
    end

    return time
end

function getTotalTime()
    if not (times and truthy(table.keys(times))) then return 0 end
    local time = 0

    for k, _ in pairs(times) do
        time = time + getTotalMapTime(k)
    end

    return time
end
