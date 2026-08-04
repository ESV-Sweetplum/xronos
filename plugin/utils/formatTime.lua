---comment
---@param t integer
---@param fmt string
---@return string
function formatTime(t, fmt)
    local seconds = t % 60
    local minutes = math.floor(t / 60) % 60
    local hours = math.floor(t / 3600)

    local displaySeconds = (seconds < 10 and '0' or '') .. seconds
    local displayMinutes = (minutes < 10 and '0' or '') .. minutes
    local displayHours = (hours < 10 and '0' or '') .. hours

    local fmtMin = fmt:gsub('mm', displayMinutes):gsub('m', minutes)
    local fmtMinSec = fmtMin:gsub('ss', displaySeconds):gsub('s', seconds)
    local fmtHrMinSec = fmtMinSec:gsub('hh', displayHours):gsub('h', hours)

    return fmtHrMinSec
end
