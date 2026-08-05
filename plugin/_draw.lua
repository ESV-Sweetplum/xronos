local curTime = state.UnixTime
local prevTime = state.GetValue('prevTime', 0)

if math.floor(curTime / 1000) - math.floor(prevTime / 1000) >= 1 then triggerTimeStep() end

state.SetValue('prevTime', curTime)

drawWidget()
