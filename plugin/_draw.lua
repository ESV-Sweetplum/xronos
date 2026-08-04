local curTime = state.UnixTime
local prevTime = state.GetValue('prevTime', 0)

if math.floor(curTime / 1000) - math.floor(prevTime / 1000) >= 1 then triggerTimeStep() end

state.SetValue('prevTime', curTime)
local ctx = imgui.GetBackgroundDrawList()

ctx.AddRectFilled(vector.New(0, 0), table.vectorize2(state.WindowSize), color.int.black)

_, scale = imgui.SliderFloat('circle scale', scale or 0.9, 0, 2)
_, scale2 = imgui.SliderFloat('i width', scale2 or 2, 0, 3)
_, dist1 = imgui.SliderInt('i distance', dist1 or 10, 0, 100)
_, thickness = imgui.SliderInt('thickness', thickness or 10, 1, 20)

ctx.AddBezierCubic(
    vector.New(870 - 270 * scale, 750 - 150 * scale),
    vector.New(870 - 270 * scale, 750 + 50 * scale),
    vector.New(870, 750 + 50 * scale),
    vector.New(870, 750 - 150 * scale),
    color.int.white,
    thickness
)

ctx.AddBezierCubic(
    vector.New(870 - 270 * scale, 750 - 150 * scale),
    vector.New(870 - 270 * scale, 750 - 350 * scale),
    vector.New(870, 750 - 350 * scale),
    vector.New(870, 750 - 150 * scale),
    color.int.white,
    thickness
)

ctx.AddLine(
    vector.New(870 - dist1 - 270 * scale - 50 * scale2, 750),
    vector.New(870 - dist1 - 270 * scale - 50 * scale2, 350),
    color.int.white,
    thickness
)
ctx.AddLine(
    vector.New(870 - dist1 - 270 * scale - 100 * scale2, 750 - thickness / 2),
    vector.New(870 - dist1 - 270 * scale, 750 - thickness / 2),
    color.int.white,
    thickness
)
ctx.AddLine(
    vector.New(870 - dist1 - 270 * scale - 100 * scale2, 350 + thickness / 2),
    vector.New(870 - dist1 - 270 * scale, 350 + thickness / 2),
    color.int.white,
    thickness
)
ctx.AddLine(vector.New(870, 750), vector.New(870, 350), color.int.white, thickness)
ctx.AddLine(vector.New(920, 750), vector.New(920, 350), color.int.white, thickness)

---Simplified version of de Casteljau's algorithm from [Stack Overflow](https://stackoverflow.com/questions/878862/drawing-part-of-a-bézier-curve-by-reusing-a-basic-bézier-curve-function).
---@param t0 number
---@param t1 number
---@param p1 Vector2
---@param p2 Vector2
---@param p3 Vector2
---@param p4 Vector2
---@param col integer
---@param thickness number
function partialBezierCubic(t0, t1, p1, p2, p3, p4, col, thickness)
    local u0 = 1.0 - t0
    local u1 = 1.0 - t1

    local qa = p1 * u0 * u0 + p2 * 2 * t0 * u0 + p3 * t0 * t0
    local qb = p1 * u1 * u1 + p2 * 2 * t1 * u1 + p3 * t1 * t1
    local qc = p2 * u0 * u0 + p3 * 2 * t0 * u0 + p4 * t0 * t0
    local qd = p2 * u1 * u1 + p3 * 2 * t1 * u1 + p4 * t1 * t1

    local np1 = qa * u0 + qc * t0
    local np2 = qa * u1 + qc * t1
    local np3 = qb * u0 + qd * t0
    local np4 = qb * u1 + qd * t1

    ctx.AddBezierCubic(np1, np2, np3, np4, col, thickness)
end

partialBezierCubic(
    0,
    1,
    vector.New(970, 750 - 150 * scale),
    vector.New(970, 750 - 350 * scale),
    vector.New(970 + 270 * scale, 750 - 350 * scale),
    vector.New(970 + 270 * scale, 750 - 150 * scale),
    color.int.white,
    thickness
)

ctx.AddLine(
    vector.New(970, 750 - 150 * scale),
    vector.New(970 + 270 * scale, 750 - 150 * scale),
    color.int.white,
    thickness
)
ctx.AddCircleFilled(vector.New(970 + 270 * scale, 750 - 150 * scale), thickness / 2, color.int.white)

partialBezierCubic(
    0,
    0.9,
    vector.New(970, 750 - 150 * scale),
    vector.New(970, 750 + 50 * scale),
    vector.New(970 + 270 * scale, 750 + 50 * scale),
    vector.New(970 + 270 * scale, 750 - 150 * scale),
    color.int.white,
    thickness
)
