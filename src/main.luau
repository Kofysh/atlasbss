-- Copyright (C) 2026 Chris12089
-- SPDX-License-Identifier: AGPL-3.0-only

while not game:IsLoaded() do
	task.wait()
end

const Services = require("@s/services")
const Player = Services.LocalPlayer

Services.WaitWhile(function()
	const gui = Player.PlayerGui:FindFirstChild("LoadingScreenGui")
	const message = if gui then gui:FindFirstChild("LoadingMessage") else nil
	return not message or message:IsA("GuiObject") and message.Visible
end, 10)

-- stylua: ignore
if _G.loading then return end
_G.loading = true

const previous_screen = _G.atlas
const ok, err = xpcall(function()
	if not require("@s/checks/executor_support")() then
		return
	end

	--this also loads other config actions
	const LibraryConfigActions = require("@s/ui_config_actions")
	require("@s/movement/field").Load()

	const ConfigSchema = require("@s/ui_schema")
	const Config = require("@s/core/config")
	Config.GenerateDefaults(ConfigSchema)
	Config.GenerateDefaults(require("@s/ui_modals").Schemas)
	require("@s/utils/autoload").LoadPlayerConfig(require("@s/utils/config").LoadConfig)

	const Title = require("@s/build_title")
	const Library = require("@s/library")(Title)
	Library:Load(ConfigSchema)
	LibraryConfigActions(Library)

	const ClaimHive = require("@s/checks/hive")
	ClaimHive()

	require("@s/listeners/hooks")
	require("@s/tasks/setup")
	require("@s/tasks").Start()
end, function(message)
	return debug.traceback(tostring(message), 2)
end)

_G.loading = nil

if not ok then
	const screen = _G.atlas
	if screen and screen ~= previous_screen then
		pcall(screen.Destroy, screen)
	end
	warn(`Atlas startup failed: {err}`)
end
