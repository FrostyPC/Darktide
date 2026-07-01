local mod = get_mod("DarktideCompanion")

local MissionHistoryViewSettings = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/mission_history_view_settings")
local UIWorkspaceSettings = mod:original_require("scripts/settings/ui/ui_workspace_settings")
local UIWidget = mod:original_require("scripts/managers/ui/ui_widget")
local ButtonPassTemplates = mod:original_require("scripts/ui/pass_templates/button_pass_templates")
local Color = Color

local panel_size = MissionHistoryViewSettings.panel_size
local row_height = MissionHistoryViewSettings.row_height
local max_visible = MissionHistoryViewSettings.max_visible_missions
local base_z = 100

local scenegraph_definition = {
	screen = UIWorkspaceSettings.screen,
	history_panel = {
		vertical_alignment = "center",
		parent = "screen",
		horizontal_alignment = "center",
		size = panel_size,
		position = { 0, 0, base_z },
	},
	close_button_area = {
		vertical_alignment = "top",
		parent = "history_panel",
		horizontal_alignment = "right",
		size = { 150, 36 },
		position = { -30, 20, base_z + 4 },
	},
	clear_button_area = {
		vertical_alignment = "top",
		parent = "history_panel",
		horizontal_alignment = "left",
		size = { 150, 36 },
		position = { 30, 20, base_z + 4 },
	},
}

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
		value = "content/ui/materials/backgrounds/terminal_basic",
		style = {
			scale_to_material = true,
			offset = { 0, 0, 1 },
			size = panel_size,
			color = Color.terminal_grid_background(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "title_text",
		value = "",
		style = {
			offset = { 0, -panel_size[2] / 2 + 24, 4 },
			size = { panel_size[1], 34 },
			font_size = 26,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_header(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "empty_text",
		value = "",
		style = {
			offset = { 0, 0, 4 },
			size = { panel_size[1] - 80, 40 },
			font_size = 15,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_body(255, true),
		},
	},
}, "history_panel")

local list_y_start = -panel_size[2] / 2 + 80
local list_x = -panel_size[1] / 2 + 30

local row_definitions = {}
for i = 1, max_visible do
	local y = list_y_start + (i - 1) * row_height
	row_definitions[#row_definitions + 1] = {
		name_id = "history_row_" .. i,
		text_style = {
			offset = { list_x, y, 4 },
			size = { panel_size[1] - 60, row_height - 2 },
			font_size = 14,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_body(255, true),
		},
	}
end

local widget_definitions = {
	panel = panel_widget,
	close_button = UIWidget.create_definition(table.clone(ButtonPassTemplates.terminal_button_small), "close_button_area", { text = "" }),
	clear_button = UIWidget.create_definition(table.clone(ButtonPassTemplates.terminal_button_small), "clear_button_area", { text = "" }),
}

for _, row in ipairs(row_definitions) do
	widget_definitions[row.name_id] = UIWidget.create_definition({
		{ pass_type = "text", value_id = "row_text", value = "", style = row.text_style },
	}, "history_panel")
end

local legend_inputs = {
	{
		input_action = "back",
		on_pressed_callback = "cb_on_close_pressed",
		display_name = "loc_close",
		alignment = "left_alignment",
	},
}

return settings("MissionHistoryViewDefinitions", {
	scenegraph_definition = scenegraph_definition,
	widget_definitions = widget_definitions,
	row_definitions = row_definitions,
	max_visible = max_visible,
	legend_inputs = legend_inputs,
})
