local mod = get_mod("DarktideCompanion")
mod.name = "DarktideCompanion"

-- ####################################################################################################################
-- ##### DarktideCompanion (mega-mod) ##################################################################################
-- ####################################################################################################################
-- This mod bundles multiple previously-separate features into a single DMF mod entry, as
-- requested, so everything ships and updates together instead of as several standalone mods:
--
--   * combat_meter   - real-time damage/kill meter overlay, end-of-mission MVP scoring + tips.
--   * build_importer - import a talent/gear build from a supported build-planner website and
--                       apply it directly (talent reset + re-apply, best-effort gear auto-equip).
--   * field_assist   - opt-in full-auto, companion/bot priority, minigame, and Havoc helpers.
--
-- Each feature lives in its own subfolder with its own <feature>.lua, <feature>_data.lua and
-- <feature>_localization.lua, and is loaded below via mod:io_dofile(). Feature modules register
-- their own hooks/views directly (hooks are additive, so this is always safe), but must NOT
-- assign to the shared DMF lifecycle callbacks (mod.update, mod.on_game_state_changed, ...)
-- themselves -- there can only be one of each on the shared `mod` object. Instead each feature
-- returns a table with optional lifecycle functions, and this file dispatches into all of them.

local features = {}

features.combat_meter = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/combat_meter")
features.build_importer = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/build_importer")
features.omnissiah_link = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/omnissiah_link")
features.field_assistance = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/field_assistance/field_assistance")

mod._features = features

-- ####################################################################################################################
-- ##### Shared DMF lifecycle dispatch ##################################################################################
-- ####################################################################################################################

function mod.update(dt)
	for _, feature in pairs(features) do
		if feature.update then
			feature.update(dt)
		end
	end
end

function mod.on_game_state_changed(status, state_name)
	for _, feature in pairs(features) do
		if feature.on_game_state_changed then
			feature.on_game_state_changed(status, state_name)
		end
	end
end

function mod.on_setting_changed(setting_id)
	for _, feature in pairs(features) do
		if feature.on_setting_changed then
			feature.on_setting_changed(setting_id)
		end
	end
end

function mod.on_all_mods_loaded()
	for _, feature in pairs(features) do
		if feature.on_all_mods_loaded then
			feature.on_all_mods_loaded()
		end
	end
end

function mod.on_unload(exit_game)
	for _, feature in pairs(features) do
		if feature.on_unload then
			feature.on_unload(exit_game)
		end
	end
end
