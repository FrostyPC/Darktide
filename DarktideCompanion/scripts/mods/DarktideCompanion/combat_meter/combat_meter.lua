local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### CombatMeter feature module ####################################################################################
-- ####################################################################################################################
-- This file is one feature module inside the DarktideCompanion mega-mod. It intentionally does
-- NOT assign to the shared DMF lifecycle slots (mod.update, mod.on_game_state_changed, ...)
-- directly -- those are single global entry points owned by DarktideCompanion.lua, which
-- dispatches into each feature module's table below. Hooks (mod:hook / mod:hook_safe) are
-- additive and safe to register directly from here.

local CombatMeter = {}

CombatMeter.stat_tracker = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/modules/stat_tracker")
CombatMeter.mvp_scoring = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/modules/mvp_scoring")
CombatMeter.awards = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/modules/awards")
CombatMeter.mission_history = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/modules/mission_history")

-- Exposed on `mod` (not just the local table) so the HUD element / view files -- which only
-- have access to `get_mod("DarktideCompanion")`, not this local table -- can reach the tracker.
mod.stat_tracker = CombatMeter.stat_tracker
mod.mvp_scoring = CombatMeter.mvp_scoring
mod.awards = CombatMeter.awards
mod.mission_history = CombatMeter.mission_history
mod.hud_visible = true

-- ####################################################################################################################
-- ##### View registration #############################################################################################
-- ####################################################################################################################

mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/combat_report_view")
mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/combat_report_view_definitions")
mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/combat_report_view_settings")
mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/mission_history_view")
mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/mission_history_view_definitions")
mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/mission_history_view_settings")

mod:register_view({
	view_name = "combat_report_view",
	view_settings = {
		init_view_function = function(ingame_ui_context)
			return true
		end,
		class = "CombatReportView",
		disable_game_world = false,
		display_name = mod:localize("report_view_display_name"),
		game_world_blur = 1.1,
		load_always = true,
		load_in_hub = true,
		package = "packages/ui/views/options_view/options_view",
		path = "DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/combat_report_view",
		state_bound = true,
		enter_sound_events = { "wwise/events/ui/play_ui_enter_short" },
		exit_sound_events = { "wwise/events/ui/play_ui_back_short" },
		wwise_states = { options = "ingame_menu" },
	},
	view_transitions = {},
	view_options = {
		close_all = false,
		close_previous = false,
		close_transition_time = nil,
		transition_time = nil,
	},
})

mod:register_view({
	view_name = "mission_history_view",
	view_settings = {
		init_view_function = function(ingame_ui_context)
			return true
		end,
		class = "MissionHistoryView",
		disable_game_world = false,
		display_name = mod:localize("history_view_title"),
		game_world_blur = 1.1,
		load_always = true,
		load_in_hub = true,
		package = "packages/ui/views/options_view/options_view",
		path = "DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/mission_history_view",
		state_bound = false,
		enter_sound_events = { "wwise/events/ui/play_ui_enter_short" },
		exit_sound_events = { "wwise/events/ui/play_ui_back_short" },
		wwise_states = { options = "ingame_menu" },
	},
	view_transitions = {},
	view_options = {
		close_all = false,
		close_previous = false,
		close_transition_time = nil,
		transition_time = nil,
	},
})

mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/combat_report_view")
mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/mission_history_view")

-- ####################################################################################################################
-- ##### HUD element registration ######################################################################################
-- ####################################################################################################################

local hud_element_script = "DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/hud/hud_element_combat_meter"
local hud_element_class = "HudElementCombatMeter"

mod:add_require_path(hud_element_script)

mod:hook(CLASS.UIHud, "init", function(func, self, elements, visibility_groups, params, ...)
	if not table.find_by_key(elements, "class_name", hud_element_class) then
		table.insert(elements, {
			filename = hud_element_script,
			class_name = hud_element_class,
			visibility_groups = {
				"alive",
				"tactical_overlay",
				"in_view",
			},
		})
	end
	func(self, elements, visibility_groups, params, ...)
end)

-- ####################################################################################################################
-- ##### Report / overlay control ######################################################################################
-- ####################################################################################################################

function CombatMeter.open_report()
	if Managers.ui and not Managers.ui:view_active("combat_report_view") then
		Managers.ui:open_view("combat_report_view", nil, false, false, nil, {}, { use_transition_ui = false })
	end
end

function CombatMeter.close_report()
	if Managers.ui and Managers.ui:view_active("combat_report_view") and not Managers.ui:is_view_closing("combat_report_view") then
		Managers.ui:close_view("combat_report_view", true)
	end
end

function CombatMeter.open_history()
	if Managers.ui and not Managers.ui:view_active("mission_history_view") then
		Managers.ui:open_view("mission_history_view", nil, false, false, nil, {}, { use_transition_ui = false })
	end
end

-- Keybind "function_call" entries are invoked by DMF as `mod[function_name]`, so these must be
-- assigned directly onto the shared mod object (not just this feature's local table). Names are
-- prefixed to avoid colliding with other feature modules in this mega-mod.
function mod.combat_meter_keybind_toggle_overlay()
	mod:set("combat_meter_show_overlay", not mod:get("combat_meter_show_overlay"), true)
end

function mod.combat_meter_keybind_open_report()
	CombatMeter.open_report()
end

-- ####################################################################################################################
-- ##### Lifecycle (dispatched from DarktideCompanion.lua) #############################################################
-- ####################################################################################################################

function CombatMeter.on_game_state_changed(status, state_name)
	if state_name == "GameplayStateRun" and status == "enter" then
		CombatMeter.stat_tracker.reset()
	elseif state_name == "GameplayStateRun" and status == "exit" then
		CombatMeter.stat_tracker.stop()
	end
end

-- Show the report automatically when the mission end screen appears, and log a summary of the
-- mission to the persistent history before doing so (see modules/mission_history.lua).
mod:hook_safe(CLASS.EndView, "on_enter", function(self, ...)
	CombatMeter.stat_tracker.stop()

	if next(CombatMeter.stat_tracker.players) then
		local mvp_result = CombatMeter.mvp_scoring.compute(CombatMeter.stat_tracker)
		CombatMeter.mission_history.record(CombatMeter.stat_tracker, mvp_result)
	end

	if mod:get("combat_meter_show_end_report") then
		CombatMeter.open_report()
	end
end)

mod:hook_safe(CLASS.EndView, "on_exit", function(self, ...)
	CombatMeter.close_report()
end)

return CombatMeter
