function getTotalDiffTime(mapName, diffName)
    if not data.times[mapName] or not data.times[mapName][diffName] then return 0 end
    return data.times[mapName][diffName].idle + data.times[mapName][diffName].active
end

function getTotalMapTime(mapName)
    local mapTimes = data.times[mapName]
    if not (mapTimes and truthy(table.keys(mapTimes))) then return 0 end
    local time = 0

    for k, _ in pairs(data.times[mapName]) do
        time = time + getTotalDiffTime(mapName, k)
    end

    return time
end

function getTotalTime()
    if not (data.times and truthy(table.keys(data.times))) then return 0 end
    local time = 0

    for k, _ in pairs(data.times) do
        time = time + getTotalMapTime(k)
    end

    return time
end
