local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### OmnissiahLink feature module ###################################################################################
-- ####################################################################################################################
-- "Connect to The Omnissiah": lets the player plug in an API key for an AI provider of their
-- choice (Claude, ChatGPT/OpenAI, DeepSeek, or any other OpenAI-compatible endpoint) and get:
--   * Advanced end-of-mission feedback on their own play, built from real Combat Meter stats.
--   * AI-suggested talent/gear builds, which can be applied with one click via the same
--     Build Importer applier used for imported website builds.
--
-- No matter which underlying provider is configured, replies are always presented in the mod as
-- coming from a single consistent persona, "The Omnissiah" (see modules/prompt_builder.lua and
-- the localization strings below) - the player never sees which company/model actually answered.

local OmnissiahLink = {}

OmnissiahLink.ai_client = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/modules/ai_client")
OmnissiahLink.prompt_builder = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/modules/prompt_builder")

-- Exposed on `mod` so the view file (which only has `get_mod("DarktideCompanion")`) can reach it.
mod.omnissiah_link = OmnissiahLink

-- ####################################################################################################################
-- ##### View registration #############################################################################################
-- ####################################################################################################################

mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/views/omnissiah_view")
mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/views/omnissiah_view_definitions")
mod:add_require_path("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/views/omnissiah_view_settings")

mod:register_view({
	view_name = "omnissiah_view",
	view_settings = {
		init_view_function = function(ingame_ui_context)
			return true
		end,
		class = "OmnissiahView",
		disable_game_world = false,
		display_name = mod:localize("omnissiah_view_display_name"),
		game_world_blur = 1.1,
		load_always = true,
		load_in_hub = true,
		package = "packages/ui/views/options_view/options_view",
		path = "DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/views/omnissiah_view",
		state_bound = false,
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

mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/views/omnissiah_view")

-- ####################################################################################################################
-- ##### Entry points ###################################################################################################
-- ####################################################################################################################

function OmnissiahLink.open_view()
	if Managers.ui and not Managers.ui:view_active("omnissiah_view") then
		Managers.ui:open_view("omnissiah_view", nil, false, false, nil, {}, { use_transition_ui = false })
	end
end

-- Keybind "function_call" entries are invoked by DMF as `mod[function_name]`.
function mod.omnissiah_link_keybind_open()
	OmnissiahLink.open_view()
end

-- Auto-offer feedback on the end-of-mission screen alongside the Combat Meter report, if the
-- player has configured an API key. Purely additive - never opens itself if no key is set, so
-- players who haven't connected an AI see no change in behavior.
mod:hook_safe(CLASS.EndView, "on_enter", function(self, ...)
	if mod:get("omnissiah_auto_offer") and mod:get("omnissiah_api_key") and mod:get("omnissiah_api_key") ~= "" then
		OmnissiahLink.open_view()
	end
end)

mod:hook_safe(CLASS.EndView, "on_exit", function(self, ...)
	if Managers.ui and Managers.ui:view_active("omnissiah_view") and not Managers.ui:is_view_closing("omnissiah_view") then
		Managers.ui:close_view("omnissiah_view", true)
	end
end)

-- Inject a button into the loadout/character screen next to the Build Importer button.
mod:hook_require("scripts/ui/views/inventory_background_view/inventory_background_view_definitions", function(instance)
	if instance.scenegraph_definition.omnissiah_button_area then
		return
	end

	instance.scenegraph_definition.omnissiah_button_area = {
		vertical_alignment = "top",
		parent = "screen",
		horizontal_alignment = "right",
		size = { 220, 44 },
		position = { -80, 140, 20 },
	}

	local ButtonPassTemplates = mod:original_require("scripts/ui/pass_templates/button_pass_templates")
	local UIWidget = mod:original_require("scripts/managers/ui/ui_widget")

	instance.widget_definitions.omnissiah_button = UIWidget.create_definition(
		table.clone(ButtonPassTemplates.terminal_button_small),
		"omnissiah_button_area",
		{ text = mod:localize("omnissiah_open_button") }
	)
end)

mod:hook_safe(CLASS.InventoryBackgroundView, "on_enter", function(self, ...)
	self._darktide_companion_omnissiah_button = self._widgets_by_name and self._widgets_by_name["omnissiah_button"]
end)

mod:hook_safe(CLASS.InventoryBackgroundView, "update", function(self, dt, t, ...)
	local widget = self._darktide_companion_omnissiah_button
	if widget and widget.content.hotspot and widget.content.hotspot.on_pressed then
		OmnissiahLink.open_view()
	end
end)

return OmnissiahLink
