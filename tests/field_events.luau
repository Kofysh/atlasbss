local fs = require("@lune/fs")
local luau = require("@lune/luau")
local vector = require("@lune/roblox").Vector3
local state = { FieldName = "Home", Root = { Position = vector.zero }, Console = { Status = function() end } }
local config = { field = "Home", sparkles = true }
local items = { Sparkles = {}, StickBug = {} }
local tasks = {}
local now = 0
local modules = {
	["@s/features/quests"] = {},
	["@s/features/quest_fields"] = {},
	["@s/remotes"] = {},
	["@s/core/manager"] = { EnabledTasks = {}, Add = function(name, fn) tasks[name] = fn end },
	["@s/core/config"] = { State = config },
	["@s/state"] = state,
	["@s/listeners/state"] = { Items = items },
	["@s/movement/field"] = {
		FieldNames = { Rose = true, Clover = true },
		Find = function(pos) return pos end,
		Set = function(name) state.FieldName = name end,
	},
	["@s/tasks/farm/get_field"] = function(_, data) return data.Field end,
}
for _, file in { "31.events", "39.setfield" } do
	local code = fs.readFile("src/tasks/main/" .. file .. ".luau"):gsub("%f[%a]const%f[%A]", "local")
	luau.load(code, { environment = {
		require = function(path) return assert(modules[path], path) end,
		os = { clock = function() return now end },
	} })()
end
local flower = { Parent = true, Position = vector.new(3, 0, 0) }
items.Sparkles[flower] = { Field = "Rose" }
assert(tasks.fieldevents() == true)
config.sparkles_roam = true
assert(tasks.fieldevents() == "farm" and state.FieldName == "Rose")
config.stickbug_follow = true
local boss = { Parent = true, Name = "Stick Bug (Lvl 5)", PrimaryPart = { Position = "Clover" } }
items.StickBug[boss] = true
assert(tasks.fieldevents() == "farm" and state.FieldName == "Clover")
items.StickBug[boss] = nil
now = 31
assert(tasks.fieldevents() == true)
assert(tasks.setfield() == "farm" and state.FieldName == "Home")
items.Sparkles[flower] = { Field = "Rose" }
assert(tasks.fieldevents() == "farm")
items.Sparkles[flower] = nil
assert(tasks.fieldevents() == true)
assert(tasks.setfield() == "farm" and state.FieldName == "Home")
print("Field events passed")
