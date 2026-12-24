function triggerTimeStep()
    local mappingTime = data.times[metadata.song][metadata.diff]
    if state.UnixTime - lastActive > data.config.activeTimeout * 1000 then
        data.times[metadata.song][metadata.diff].idle = tonumber(mappingTime.idle) + 1
    else
        data.times[metadata.song][metadata.diff].active = tonumber(mappingTime.active) + 1
    end
    writeData()
end
