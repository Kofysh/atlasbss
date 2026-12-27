const Manager = require("@s/core/manager")
const Config = require("@s/core/config").State
const Field = require("@s/movement/field")
const State = require("@s/state")
const Items = require("@s/listeners/state").Items
const GetField = require("@s/tasks/farm/get_field")

const deadlines = setmetatable({}, { __mode = "k" })

const function selectField()
	if Config.stickbug_follow then
		for model in Items.StickBug do
			const root = model.PrimaryPart
			if model.Parent and root and string.match(model.Name, "^Stick Bug%f[%A]") then
				const field = Field.Find(root.Position)
				if field and Field.FieldNames[field] then
					return field
				end
			end
		end
	end

	if not Config.sparkles or not Config.sparkles_roam then
		return nil
	end

	const now = os.clock()
	const origin = State.Root.Position
	local best, target, distance
	for flower, data in Items.Sparkles do
		if not flower.Parent or deadlines[data] and deadlines[data] <= now then
			continue
		end
		const field = GetField(flower.Position, data, Items.Sparkles, flower)
		if not field or not Field.FieldNames[field] then
			continue
		end
		const score = if field == State.FieldName then 0 else (flower.Position - origin).Magnitude
		if not distance or score < distance then
			best, target, distance = field, data, score
		end
	end
	if target and not deadlines[target] then
		deadlines[target] = now + 30
	end
	return best
end

Manager.Add("fieldevents", function()
	if not Config.stickbug_follow and not (Config.sparkles and Config.sparkles_roam) then
		return true
	end
	const field = selectField()
	if not field then
		return true
	end
	if field ~= State.FieldName then
		Field.Set(field, true, true)
	end
	return "farm"
end)

Manager.EnabledTasks.fieldevents = true
return true
