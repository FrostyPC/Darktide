local mod = get_mod("DarktideCompanion")

local OmnissiahViewSettings = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/views/omnissiah_view_settings")
local UIWorkspaceSettings = mod:original_require("scripts/settings/ui/ui_workspace_settings")
local UIWidget = mod:original_require("scripts/managers/ui/ui_widget")
local UIFontSettings = mod:original_require("scripts/managers/ui/ui_font_settings")
local TextInputPassTemplates = mod:original_require("scripts/ui/pass_templates/text_input_pass_templates")
local ButtonPassTemplates = mod:original_require("scripts/ui/pass_templates/button_pass_templates")
local Color = Color

local panel_size = OmnissiahViewSettings.panel_size
local request_input_size = OmnissiahViewSettings.request_input_size
local button_size = OmnissiahViewSettings.button_size
local reply_area_size = OmnissiahViewSettings.reply_area_size
local base_z = 100

local scenegraph_definition = {
	screen = UIWorkspaceSettings.screen,
	omnissiah_panel = {
		vertical_alignment = "center",
		parent = "screen",
		horizontal_alignment = "center",
		size = panel_size,
		position = { 0, 0, base_z },
	},
	reply_area = {
		vertical_alignment = "top",
		parent = "omnissiah_panel",
		horizontal_alignment = "center",
		size = reply_area_size,
		position = { 0, -panel_size[2] / 2 + 150, base_z + 4 },
	},
	request_input_area = {
		vertical_alignment = "center",
		parent = "omnissiah_panel",
		horizontal_alignment = "center",
		size = request_input_size,
		position = { 0, panel_size[2] / 2 - 110, base_z + 4 },
	},
	feedback_button_area = {
		vertical_alignment = "center",
		parent = "omnissiah_panel",
		horizontal_alignment = "center",
		size = button_size,
		position = { -320, panel_size[2] / 2 - 55, base_z + 4 },
	},
	build_button_area = {
		vertical_alignment = "center",
		parent = "omnissiah_panel",
		horizontal_alignment = "center",
		size = button_size,
		position = { -110, panel_size[2] / 2 - 55, base_z + 4 },
	},
	apply_build_button_area = {
		vertical_alignment = "center",
		parent = "omnissiah_panel",
		horizontal_alignment = "center",
		size = button_size,
		position = { 110, panel_size[2] / 2 - 55, base_z + 4 },
	},
	close_button_area = {
		vertical_alignment = "center",
		parent = "omnissiah_panel",
		horizontal_alignment = "center",
		size = button_size,
		position = { 320, panel_size[2] / 2 - 55, base_z + 4 },
	},
	-- "Rite of Connection" setup panel: only visible until an API key is saved, then can be
	-- reopened via the setup button. Kept as a separate overlay area on top of the main panel.
	setup_area = {
		vertical_alignment = "center",
		parent = "screen",
		horizontal_alignment = "center",
		size = { panel_size[1] - 60, panel_size[2] - 60 },
		position = { 0, 0, base_z + 20 },
	},
	setup_key_input_area = {
		vertical_alignment = "center",
		parent = "setup_area",
		horizontal_alignment = "center",
		size = request_input_size,
		position = { 0, -40, base_z + 24 },
	},
	setup_model_input_area = {
		vertical_alignment = "center",
		parent = "setup_area",
		horizontal_alignment = "center",
		size = { request_input_size[1], 36 },
		position = { 0, 20, base_z + 24 },
	},
	setup_endpoint_input_area = {
		vertical_alignment = "center",
		parent = "setup_area",
		horizontal_alignment = "center",
		size = { request_input_size[1], 36 },
		position = { 0, 68, base_z + 24 },
	},
	setup_save_button_area = {
		vertical_alignment = "center",
		parent = "setup_area",
		horizontal_alignment = "center",
		size = button_size,
		position = { -110, 130, base_z + 24 },
	},
	setup_cancel_button_area = {
		vertical_alignment = "center",
		parent = "setup_area",
		horizontal_alignment = "center",
		size = button_size,
		position = { 110, 130, base_z + 24 },
	},
	setup_button_area = {
		vertical_alignment = "center",
		parent = "omnissiah_panel",
		horizontal_alignment = "left",
		size = { 160, 36 },
		position = { 20, -panel_size[2] / 2 + 100, base_z + 4 },
	},
}

-- Terminal/console chrome, consistent with the rest of the mod, so this reads as a native
-- Darktide "cogitator terminal" rather than a foreign chat window.
local panel_widget = UIWidget.create_definition({
	{
		pass_type = "texture",
		value = "content/ui/materials/frames/dropshadow_heavy",
		style = {
			scale_to_material = true,
			offset = { 0, 0, 0 },
			size = { panel_size[1] + 6, panel_size[2] + 6 },
			color = Color.black(255, true),
		},
	},
	{
		pass_type = "texture",
		value = "content/ui/materials/frames/inner_shadow_medium",
		style = {
			scale_to_material = true,
			offset = { 0, 0, 1 },
			size = { panel_size[1] - 24, panel_size[2] - 28 },
			color = Color.terminal_grid_background(255, true),
		},
	},
	{
		pass_type = "texture",
		value = "content/ui/materials/backgrounds/terminal_basic",
		style = {
			scale_to_material = true,
			offset = { 0, 0, 2 },
			size = panel_size,
			color = Color.terminal_grid_background(255, true),
		},
	},
	{
		pass_type = "texture",
		value = "content/ui/materials/frames/premium_store/details_upper",
		style = {
			scale_to_material = true,
			offset = { 0, -panel_size[2] / 2, base_z + 3 },
			size = { panel_size[1], 90 },
			color = Color.terminal_corner_selected(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "title_text",
		value = "THE OMNISSIAH",
		style = {
			offset = { 0, -panel_size[2] / 2 + 22, 4 },
			size = { panel_size[1], 40 },
			font_size = 30,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_header(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "subtitle_text",
		value = "",
		style = {
			offset = { 0, -panel_size[2] / 2 + 68, 4 },
			size = { panel_size[1] - 80, 24 },
			font_size = 13,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_body(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "status_text",
		value = "",
		style = {
			offset = { 0, panel_size[2] / 2 - 30, 4 },
			size = { panel_size[1] - 80, 24 },
			font_size = 13,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.ui_hud_green_light(255, true),
		},
	},
}, "omnissiah_panel")

local reply_widget = UIWidget.create_definition({
	{
		pass_type = "texture",
		value = "content/ui/materials/backgrounds/default_square",
		style = {
			offset = { 0, 0, 0 },
			size = reply_area_size,
			color = Color.terminal_background(160, true),
		},
	},
	{
		pass_type = "text",
		value_id = "reply_text",
		value = "",
		style = {
			offset = { 16, 14, 1 },
			size = { reply_area_size[1] - 32, reply_area_size[2] - 28 },
			font_size = 15,
			line_spacing = 1.25,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "top",
			text_color = Color.terminal_text_body(255, true),
		},
	},
}, "reply_area")

local request_input_widget = UIWidget.create_definition(
	table.clone(TextInputPassTemplates.terminal_input_field),
	"request_input_area",
	{
		placeholder_text = "",
		max_length = 240,
	}
)

local function terminal_button(area_scenegraph_id)
	return UIWidget.create_definition(
		table.clone(ButtonPassTemplates.terminal_button_small),
		area_scenegraph_id,
		{ text = "" }
	)
end

-- Setup ("Rite of Connection") overlay -----------------------------------------------------------

local setup_panel_size = { panel_size[1] - 60, panel_size[2] - 60 }

local setup_background_widget = UIWidget.create_definition({
	{
		pass_type = "texture",
		value = "content/ui/materials/frames/dropshadow_heavy",
		style = {
			scale_to_material = true,
			offset = { 0, 0, 0 },
			size = { setup_panel_size[1] + 6, setup_panel_size[2] + 6 },
			color = Color.black(255, true),
		},
	},
	{
		pass_type = "texture",
		value = "content/ui/materials/backgrounds/terminal_basic",
		style = {
			scale_to_material = true,
			offset = { 0, 0, 1 },
			size = setup_panel_size,
			color = Color.terminal_grid_background(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "setup_title_text",
		value = "",
		style = {
			offset = { 0, -setup_panel_size[2] / 2 + 24, 4 },
			size = { setup_panel_size[1], 40 },
			font_size = 24,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_header(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "setup_instructions_text",
		value = "",
		style = {
			offset = { 30, -setup_panel_size[2] / 2 + 70, 4 },
			size = { setup_panel_size[1] - 60, setup_panel_size[2] * 0.45 },
			font_size = 14,
			line_spacing = 1.25,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "top",
			text_color = Color.terminal_text_body(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "setup_key_label_text",
		value = "",
		style = {
			offset = { -request_input_size[1] / 2, -80, 4 },
			size = { request_input_size[1], 20 },
			font_size = 13,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_body(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "setup_status_text",
		value = "",
		style = {
			offset = { 0, setup_panel_size[2] / 2 - 40, 4 },
			size = { setup_panel_size[1] - 60, 24 },
			font_size = 13,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.ui_hud_green_light(255, true),
		},
	},
}, "setup_area")

local setup_key_input_widget = UIWidget.create_definition(
	table.clone(TextInputPassTemplates.terminal_input_field),
	"setup_key_input_area",
	{ placeholder_text = "", max_length = 300 }
)

local setup_model_input_widget = UIWidget.create_definition(
	table.clone(TextInputPassTemplates.terminal_input_field),
	"setup_model_input_area",
	{ placeholder_text = "", max_length = 120 }
)

local setup_endpoint_input_widget = UIWidget.create_definition(
	table.clone(TextInputPassTemplates.terminal_input_field),
	"setup_endpoint_input_area",
	{ placeholder_text = "", max_length = 300 }
)

local widget_definitions = {
	panel = panel_widget,
	reply = reply_widget,
	request_input = request_input_widget,
	feedback_button = terminal_button("feedback_button_area"),
	build_button = terminal_button("build_button_area"),
	apply_build_button = terminal_button("apply_build_button_area"),
	close_button = terminal_button("close_button_area"),
	setup_button = terminal_button("setup_button_area"),

	setup_background = setup_background_widget,
	setup_key_input = setup_key_input_widget,
	setup_model_input = setup_model_input_widget,
	setup_endpoint_input = setup_endpoint_input_widget,
	setup_save_button = terminal_button("setup_save_button_area"),
	setup_cancel_button = terminal_button("setup_cancel_button_area"),
}

local legend_inputs = {
	{
		input_action = "back",
		on_pressed_callback = "cb_on_close_pressed",
		display_name = "loc_close",
		alignment = "left_alignment",
	},
}

return settings("OmnissiahViewDefinitions", {
	scenegraph_definition = scenegraph_definition,
	widget_definitions = widget_definitions,
	legend_inputs = legend_inputs,
})
