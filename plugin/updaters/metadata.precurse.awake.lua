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
