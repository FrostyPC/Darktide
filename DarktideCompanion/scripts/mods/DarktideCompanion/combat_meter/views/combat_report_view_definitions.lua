local mod = get_mod("DarktideCompanion")

local CombatReportViewSettings = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/combat_report_view_settings")
local UIWorkspaceSettings = mod:original_require("scripts/settings/ui/ui_workspace_settings")
local UIWidget = mod:original_require("scripts/managers/ui/ui_widget")
local UIFontSettings = mod:original_require("scripts/managers/ui/ui_font_settings")
local Color = Color

local panel_size = CombatReportViewSettings.panel_size
local row_height = CombatReportViewSettings.row_height
local header_height = CombatReportViewSettings.header_height
local columns = CombatReportViewSettings.column_widths
local tips_panel_width = CombatReportViewSettings.tips_panel_width
local max_rows = 4
local base_z = 100

local scenegraph_definition = {
	screen = UIWorkspaceSettings.screen,
	report_panel = {
		vertical_alignment = "center",
		parent = "screen",
		horizontal_alignment = "center",
		size = panel_size,
		position = { 0, 0, base_z },
	},
}

-- Panel chrome reuses the vanilla terminal/console frame materials so the report screen
-- reads as a native Darktide menu rather than a bolted-on overlay.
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
		value = "MISSION REPORT",
		style = {
			offset = { 0, -panel_size[2] / 2 + 20, 4 },
			size = { panel_size[1], 40 },
			font_size = 32,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_header(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "mvp_banner_text",
		value = "",
		style = {
			offset = { 0, -panel_size[2] / 2 + 60, 4 },
			size = { panel_size[1] - 40, 30 },
			font_size = 18,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.ui_hud_green_light(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "awards_text",
		value = "",
		style = {
			offset = { 0, -panel_size[2] / 2 + 84, 4 },
			size = { panel_size[1] - 40, 20 },
			font_size = 13,
			text_horizontal_alignment = "center",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_body(255, true),
		},
	},
}, "report_panel")

-- Column headers -------------------------------------------------------------------------------------

local header_y = -panel_size[2] / 2 + 110
local table_x_start = -panel_size[1] / 2 + 30

local column_order = { "name", "damage", "share", "kills", "damage_taken", "downs", "revives", "score" }
local column_x = {}
do
	local x = table_x_start
	for _, key in ipairs(column_order) do
		column_x[key] = x
		x = x + columns[key]
	end
end

local function header_style(key, align)
	return {
		offset = { column_x[key], header_y, 4 },
		size = { columns[key], 26 },
		font_size = 15,
		text_horizontal_alignment = align or "left",
		text_vertical_alignment = "center",
		text_color = Color.terminal_text_header(255, true),
	}
end

local header_row_widget = UIWidget.create_definition({
	{ pass_type = "text", value_id = "col_name", value = "OPERATIVE", style = header_style("name") },
	{ pass_type = "text", value_id = "col_damage", value = "DAMAGE", style = header_style("damage", "right") },
	{ pass_type = "text", value_id = "col_share", value = "%TEAM", style = header_style("share", "right") },
	{ pass_type = "text", value_id = "col_kills", value = "KILLS", style = header_style("kills", "right") },
	{ pass_type = "text", value_id = "col_damage_taken", value = "DMG TAKEN", style = header_style("damage_taken", "right") },
	{ pass_type = "text", value_id = "col_downs", value = "DOWNS", style = header_style("downs", "right") },
	{ pass_type = "text", value_id = "col_revives", value = "REVIVES", style = header_style("revives", "right") },
	{ pass_type = "text", value_id = "col_score", value = "SCORE", style = header_style("score", "right") },
}, "report_panel")

-- Player rows -----------------------------------------------------------------------------------------

local row_definitions = {}

for i = 1, max_rows do
	local y = header_y + 36 + (i - 1) * row_height

	local function cell_style(key, align)
		return {
			offset = { column_x[key], y, 4 },
			size = { columns[key], row_height - 4 },
			font_size = 15,
			text_horizontal_alignment = align or "left",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_body(255, true),
		}
	end

	local highlight_style = {
		offset = { table_x_start - 6, y, 3 },
		size = { panel_size[1] - 60, row_height - 2 },
		color = Color.terminal_background_selected(0, true),
	}

	local row_name = "report_row_" .. i

	local share_style = cell_style("share", "right")
	share_style.text_color = Color.ui_hud_green_light(255, true)

	row_definitions[#row_definitions + 1] = {
		name_id = row_name,
		highlight_style = highlight_style,
		name_style = cell_style("name"),
		damage_style = cell_style("damage", "right"),
		share_style = share_style,
		kills_style = cell_style("kills", "right"),
		damage_taken_style = cell_style("damage_taken", "right"),
		downs_style = cell_style("downs", "right"),
		revives_style = cell_style("revives", "right"),
		score_style = cell_style("score", "right"),
	}
end

local widget_definitions = {
	panel = panel_widget,
	header_row = header_row_widget,
}

for _, row in ipairs(row_definitions) do
	widget_definitions[row.name_id] = UIWidget.create_definition({
		{ pass_type = "rect", style_id = "highlight", style = row.highlight_style },
		{ pass_type = "text", value_id = "name_text", value = "", style = row.name_style },
		{ pass_type = "text", value_id = "damage_text", value = "", style = row.damage_style },
		{ pass_type = "text", value_id = "share_text", value = "", style = row.share_style },
		{ pass_type = "text", value_id = "kills_text", value = "", style = row.kills_style },
		{ pass_type = "text", value_id = "damage_taken_text", value = "", style = row.damage_taken_style },
		{ pass_type = "text", value_id = "downs_text", value = "", style = row.downs_style },
		{ pass_type = "text", value_id = "revives_text", value = "", style = row.revives_style },
		{ pass_type = "text", value_id = "score_text", value = "", style = row.score_style },
	}, "report_panel")
end

-- Tips panel --------------------------------------------------------------------------------------------

local tips_y_start = header_y + 36 + max_rows * row_height + 30
local tips_x = -panel_size[1] / 2 + 30

widget_definitions.tips_header = UIWidget.create_definition({
	{
		pass_type = "text",
		value_id = "tips_header_text",
		value = "COACHING TIPS",
		style = {
			offset = { tips_x, tips_y_start, 4 },
			size = { panel_size[1] - 60, 26 },
			font_size = 18,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "center",
			text_color = Color.terminal_text_header(255, true),
		},
	},
}, "report_panel")

widget_definitions.tips_body = UIWidget.create_definition({
	{
		pass_type = "text",
		value_id = "tips_body_text",
		value = "",
		style = {
			offset = { tips_x, tips_y_start + 30, 4 },
			size = { panel_size[1] - 60, panel_size[2] / 2 - (tips_y_start + 30) - 30 },
			font_size = 14,
			line_spacing = 1.2,
			text_horizontal_alignment = "left",
			text_vertical_alignment = "top",
			text_color = Color.terminal_text_body(255, true),
		},
	},
}, "report_panel")

-- History button ----------------------------------------------------------------------------------------

local ButtonPassTemplates = mod:original_require("scripts/ui/pass_templates/button_pass_templates")

scenegraph_definition.history_button_area = {
	vertical_alignment = "top",
	parent = "report_panel",
	horizontal_alignment = "right",
	size = { 170, 36 },
	position = { -30, 20, base_z + 4 },
}

widget_definitions.history_button = UIWidget.create_definition(
	table.clone(ButtonPassTemplates.terminal_button_small),
	"history_button_area",
	{ text = "" }
)

local legend_inputs = {
	{
		input_action = "back",
		on_pressed_callback = "cb_on_close_pressed",
		display_name = "loc_close",
		alignment = "left_alignment",
	},
}

return settings("CombatReportViewDefinitions", {
	scenegraph_definition = scenegraph_definition,
	widget_definitions = widget_definitions,
	row_definitions = row_definitions,
	max_rows = max_rows,
	legend_inputs = legend_inputs,
})
