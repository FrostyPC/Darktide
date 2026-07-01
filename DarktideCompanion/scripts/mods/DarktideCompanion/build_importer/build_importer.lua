local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### BuildImporter feature module ##################################################################################
-- ####################################################################################################################
-- Lets a player paste a link to a supported online build planner and apply that build directly
-- to their character: talent tree reset + re-apply, then best-effort auto-equip of matching owned
-- gear. See modules/build_fetcher.lua, modules/build_parser.lua and modules/build_applier.lua for
-- the actual implementation and their documented limitations.

local BuildImporter = {}

BuildImporter.fetcher = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/modules/build_fetcher")
BuildImporter.parser = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/modules/build_parser")
BuildImporter.applier = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/modules/build_applier")

-- Exposed on `mod` so the view file (which only has `get_mod("DarktideCompanion")`) can reach it.
mod.build_importer = BuildImporter

-- ####################################################################################################################
-- ##### View registration #############################################################################################
-- ####################################################################################################################

mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/views/build_importer_view")
mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/views/build_importer_view_definitions")
mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/views/build_importer_view_settings")

mod:register_view({
	view_name = "build_importer_view",
	view_settings = {
		init_view_function = function(ingame_ui_context)
			return true
		end,
		class = "BuildImporterView",
		disable_game_world = false,
		display_name = mod:localize("importer_view_display_name"),
		game_world_blur = 1.1,
		load_always = true,
		load_in_hub = true,
		package = "packages/ui/views/options_view/options_view",
		path = "DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/views/build_importer_view",
		state_bound = true,
		enter_sound_events = { "wwise/events/ui/play_ui_enter_short" },
		exit_sound_events = { "wwise/events/ui/play_ui_back_short" },
		wwise_states = { options = "ingame_menu" },
	},
	view_transitions = {},
	view_options = {
		close_all = true,
		close_previous = false,
		close_transition_time = nil,
		transition_time = nil,
	},
})

mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/views/build_importer_view")

-- ####################################################################################################################
-- ##### Entry points ###################################################################################################
-- ####################################################################################################################

function BuildImporter.open_view()
	if Managers.ui and not Managers.ui:view_active("build_importer_view") then
		Managers.ui:open_view("build_importer_view", nil, false, false, nil, {}, { use_transition_ui = false })
	end
end

-- Keybind "function_call" entries are invoked by DMF as `mod[function_name]`.
function mod.build_importer_keybind_open()
	BuildImporter.open_view()
end

-- Inject a button into the character/inventory background view's loadout/profile area so players
-- can find the importer without needing the keybind. Mirrors how other mods (e.g. LoadoutNames)
-- inject widgets into existing vanilla views via hook_require.
mod:hook_require("scripts/ui/views/inventory_background_view/inventory_background_view_definitions", function(instance)
	if instance.scenegraph_definition.build_importer_button_area then
		return
	end

	instance.scenegraph_definition.build_importer_button_area = {
		vertical_alignment = "top",
		parent = "screen",
		horizontal_alignment = "right",
		size = { 220, 44 },
		position = { -80, 90, 20 },
	}

	local ButtonPassTemplates = mod:original_require("scripts/ui/pass_templates/button_pass_templates")
	local UIWidget = mod:original_require("scripts/managers/ui/ui_widget")

	instance.widget_definitions.build_importer_button = UIWidget.create_definition(
		table.clone(ButtonPassTemplates.terminal_button_small),
		"build_importer_button_area",
		{ text = mod:localize("importer_open_button") }
	)
end)

mod:hook_safe(CLASS.InventoryBackgroundView, "on_enter", function(self, ...)
	self._darktide_companion_build_importer_button = self._widgets_by_name and self._widgets_by_name["build_importer_button"]
end)

mod:hook_safe(CLASS.InventoryBackgroundView, "update", function(self, dt, t, ...)
	local widget = self._darktide_companion_build_importer_button
	if widget and widget.content.hotspot and widget.content.hotspot.on_pressed then
		BuildImporter.open_view()
	end
end)

return BuildImporter
