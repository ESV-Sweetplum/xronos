times = read() or {}

if not times[metadata.song] then times[metadata.song] = {} end
if not times[metadata.song][metadata.diff] then
    times[metadata.song][metadata.diff] = {
        version = 1,
        idle = 0,
        active = 0,
        lastOpened = state.UnixTime,
    }
else
    times[metadata.song][metadata.diff].lastOpened = state.UnixTime
end
write(times)
