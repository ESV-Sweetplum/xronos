local curTime = state.UnixTime
local prevTime = state.GetValue('prevTime', 0)

if math.floor(curTime / 1000) - math.floor(prevTime / 1000) >= 1 then triggerTimeStep() end

state.SetValue('prevTime', curTime)

drawWidget()
if OPENED_SETTINGS then drawSettings() end

local ctx = imgui.GetForegroundDrawList()
local dim = table.vectorize2(state.WindowSize)

-- ctx.AddRectFilled(vctr2(0), dim, math.floor(math.random() * (255 * (16 ^ 6 + 16 ^ 4 + 16 ^ 2 + 1))))
