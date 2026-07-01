local mod = get_mod("DarktideCompanion")

local BuildImporterViewSettings = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/views/build_importer_view_settings")
local UIWorkspaceSettings = mod:original_require("scripts/settings/ui/ui_workspace_settings")
local UIWidget = mod:original_require("scripts/managers/ui/ui_widget")
local UIFontSettings = mod:original_require("scripts/managers/ui/ui_font_settings")
local TextInputPassTemplates = mod:original_require("scripts/ui/pass_templates/text_input_pass_templates")
local ButtonPassTemplates = mod:original_require("scripts/ui/pass_templates/button_pass_templates")
local Color = Color

local panel_size = BuildImporterViewSettings.panel_size
local input_field_size = BuildImporterViewSettings.input_field_size
local button_size = BuildImporterViewSettings.button_size
local base_z = 100

local scenegraph_definition = {
	screen = UIWorkspaceSettings.screen,
	importer_panel = {
		vertical_alignment = "center",
		parent = "screen",
		horizontal_alignment = "center",
		size = panel_size,
		position = { 0, 0, base_z },
	},
	url_input_area = {
		vertical_alignment = "center",
		parent = "importer_panel",
		horizontal_alignment = "center",
		size = input_field_size,
		position = { 0, -30, base_z + 4 },
	},
	import_button_area = {
		vertical_alignment = "center",
		parent = "importer_panel",
		horizontal_alignment = "center",
		size = button_size,
		position = { -110, 40, base_z + 4 },
	},
	close_button_area = {
		vertical_alignment = "center",
		parent = "importer_panel",
		horizontal_alignment = "center",
		size = button_size,
		position = { 110, 40, base_z + 4 },
	},
}

-- Panel chrome reuses the vanilla terminal/console frame materials, same as the combat report
-- view, so this dialog looks like a native Darktide menu.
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
		value = "IMPORT BUILD",
		style = {
			offset = { 0, -panel_size[2] / 2 + 24, 4 },
			size = { panel_size[1], 40 },
			font_size = 30,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_header(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "instructions_text",
		value = "",
		style = {
			offset = { 0, -panel_size[2] / 2 + 78, 4 },
			size = { panel_size[1] - 80, 40 },
			font_size = 14,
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
			offset = { 0, panel_size[2] / 2 - 90, 4 },
			size = { panel_size[1] - 80, 60 },
			font_size = 14,
			line_spacing = 1.2,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "top",
			text_color = Color.ui_hud_green_light(255, true),
		},
	},
}, "importer_panel")

local url_input_widget = UIWidget.create_definition(
	table.clone(TextInputPassTemplates.terminal_input_field),
	"url_input_area",
	{
		placeholder_text = mod:localize("importer_url_placeholder"),
		max_length = 300,
	}
)

local import_button_widget = UIWidget.create_definition(
	table.clone(ButtonPassTemplates.terminal_button),
	"import_button_area",
	{ text = "" }
)

local close_button_widget = UIWidget.create_definition(
	table.clone(ButtonPassTemplates.terminal_button),
	"close_button_area",
	{ text = "" }
)

local widget_definitions = {
	panel = panel_widget,
	url_input = url_input_widget,
	import_button = import_button_widget,
	close_button = close_button_widget,
}

local legend_inputs = {
	{
		input_action = "back",
		on_pressed_callback = "cb_on_close_pressed",
		display_name = "loc_close",
		alignment = "left_alignment",
	},
}

return settings("BuildImporterViewDefinitions", {
	scenegraph_definition = scenegraph_definition,
	widget_definitions = widget_definitions,
	legend_inputs = legend_inputs,
})
