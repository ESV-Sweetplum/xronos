---@class (exact) XronosEntry
---@field version integer
---@field idle integer
---@field active integer
---@field lastOpened integer

---@alias XronosTimes { [string]: { [string]: XronosEntry } }

---@class (exact) XronosData
---@field times XronosTimes
---@field items { [string]: boolean }
---@field config { [string]: any }

data = read()
if not data then -- First time loading
    data = { config = DEFAULT_CONFIG, times = {}, items = {
        Active = true,
        Idle = true,
    } } ---@type XronosData
end

-- For backwards compatability, each param needs its own instantiation phase

if not data.items then data.items = {
    Active = true,
    Idle = true,
} end
for item, label in pairs(COMPONENTS) do
    if data.items[item] == nil then data.items[item] = false end
    if type(data.items[item] == 'string') then data.items[item] = truthy(data.items[item]) end
end

if not data.config then data.config = DEFAULT_CONFIG end
for k, default in pairs(DEFAULT_CONFIG) do
    if data.config[k] == nil then data.config[k] = default end
    if tonumber(data.config[k]) ~= nil then data.config[k] = tonumber(data.config[k]) end
end

if not data.times then
    data.times = data or {} ---@type XronosTimes
end

function initialize()
    if not data.times[metadata.song] then data.times[metadata.song] = {} end
    if not data.times[metadata.song][metadata.diff] then
        data.times[metadata.song][metadata.diff] = {
            version = 1,
            idle = 0,
            active = 0,
            lastOpened = state.UnixTime,
        }
    else
        data.times[metadata.song][metadata.diff].lastOpened = state.UnixTime
    end
end
initialize()

for k, v in pairs(data.times[metadata.song][metadata.diff]) do
    data.times[metadata.song][metadata.diff][k] = tonumber(v)
end

writeData()
