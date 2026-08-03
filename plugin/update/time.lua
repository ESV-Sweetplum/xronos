function triggerTimeStep()
    local mappingTime = times[metadata.song][metadata.diff]
    if state.UnixTime - lastActive > ACTIVE_TIMEOUT * 1000 then
        times[metadata.song][metadata.diff].idle = tonumber(mappingTime.idle) + 1
    else
        times[metadata.song][metadata.diff].active = tonumber(mappingTime.active) + 1
    end
    write(times)
end
