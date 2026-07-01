local mod = get_mod("DarktideCompanion")

local CombatMeterHudSettings = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/hud/hud_element_combat_meter_settings")
local UIWorkspaceSettings = mod:original_require("scripts/settings/ui/ui_workspace_settings")
local UIWidget = mod:original_require("scripts/managers/ui/ui_widget")
local UIFontSettings = mod:original_require("scripts/managers/ui/ui_font_settings")
local Color = Color

local panel_size = CombatMeterHudSettings.panel_size
local row_height = CombatMeterHudSettings.row_height
local header_height = CombatMeterHudSettings.header_height
local max_rows = CombatMeterHudSettings.max_rows
local position = CombatMeterHudSettings.position

local scenegraph_definition = {
	screen = UIWorkspaceSettings.screen,
	combat_meter_panel = {
		vertical_alignment = "bottom",
		parent = "screen",
		horizontal_alignment = "right",
		size = panel_size,
		position = position,
	},
}

local header_style = table.clone(UIFontSettings.body_small)
header_style.offset = { 10, 4, 2 }
header_style.font_size = 16
header_style.text_color = Color.terminal_text_body(255, true)
header_style.text_horizontal_alignment = "left"
header_style.text_vertical_alignment = "center"

-- Panel chrome intentionally mirrors the game's own terminal/console styling (same materials
-- used by the vanilla scoreboard and options menus) so the overlay reads as a native HUD
-- element rather than a foreign UI. Layering: drop shadow -> inner shadow -> terminal
-- background -> header divider strip -> header text.
local background_widget = UIWidget.create_definition({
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
			size = { panel_size[1] - 4, panel_size[2] - 4 },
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
			color = Color.terminal_grid_background(220, true),
		},
	},
	{
		pass_type = "texture",
		value = "content/ui/materials/frames/premium_store/details_upper",
		style = {
			scale_to_material = true,
			offset = { 0, 0, 3 },
			size = { panel_size[1], header_height + 6 },
			color = Color.terminal_corner_selected(255, true),
		},
	},
	{
		pass_type = "text",
		value_id = "header_text",
		value = "COMBAT METER",
		style = header_style,
	},
}, "combat_meter_panel")

-- Column layout (left to right): operative name, damage bar + number, kill count,
-- % of total team damage. Threat/specials credit is folded into the damage bar's fill color
-- (see hud_element_combat_meter.lua) rather than a separate column, keeping the overlay compact.
local name_column_width = panel_size[1] * 0.30
local bar_column_x = name_column_width + 6
local bar_column_width = CombatMeterHudSettings.bar_max_width
local kills_column_x = bar_column_x + bar_column_width + 34
local kills_column_width = 40
local share_column_x = panel_size[1] - 46
local share_column_width = 40

local header_row_style_base = {
	font_size = 11,
	text_vertical_alignment = "center",
	text_color = Color.terminal_text_body(180, true),
}

local function header_cell_style(x, width, align)
	local style = table.clone(header_row_style_base)
	style.offset = { x, header_height - 14, 3 }
	style.size = { width, 16 }
	style.text_horizontal_alignment = align
	return style
end

local header_row_widget = UIWidget.create_definition({
	{ pass_type = "text", value_id = "hdr_kills", value = "K", style = header_cell_style(kills_column_x, kills_column_width, "right") },
	{ pass_type = "text", value_id = "hdr_share", value = "%TEAM", style = header_cell_style(share_column_x, share_column_width, "right") },
}, "combat_meter_panel")

local row_definitions = {}

for i = 1, max_rows do
	local y_offset = -(header_height + (i - 1) * row_height)
	local bar_height = row_height * 0.55

	local name_style = table.clone(UIFontSettings.body_small)
	name_style.offset = { 10, y_offset, 3 }
	name_style.size = { name_column_width, row_height }
	name_style.font_size = 13
	name_style.text_horizontal_alignment = "left"
	name_style.text_vertical_alignment = "center"
	name_style.text_color = Color.terminal_text_body(255, true)

	local bar_style = {
		offset = { bar_column_x, y_offset + row_height * 0.22, 2 },
		size = { 0, bar_height },
		color = Color.terminal_stat_bar_foreground(255, true),
	}

	local bar_bg_style = {
		offset = { bar_column_x, y_offset + row_height * 0.22, 1 },
		size = { bar_column_width, bar_height },
		color = Color.terminal_stat_bar_background(255, true),
	}

	local damage_value_style = table.clone(UIFontSettings.body_small)
	damage_value_style.offset = { bar_column_x + bar_column_width + 4, y_offset, 3 }
	damage_value_style.size = { 60, row_height }
	damage_value_style.font_size = 12
	damage_value_style.text_horizontal_alignment = "left"
	damage_value_style.text_vertical_alignment = "center"
	damage_value_style.text_color = Color.terminal_text_header(255, true)

	local kills_style = table.clone(UIFontSettings.body_small)
	kills_style.offset = { kills_column_x, y_offset, 3 }
	kills_style.size = { kills_column_width, row_height }
	kills_style.font_size = 13
	kills_style.text_horizontal_alignment = "right"
	kills_style.text_vertical_alignment = "center"
	kills_style.text_color = Color.terminal_text_body(255, true)

	local share_style = table.clone(UIFontSettings.body_small)
	share_style.offset = { share_column_x, y_offset, 3 }
	share_style.size = { share_column_width, row_height }
	share_style.font_size = 13
	share_style.text_horizontal_alignment = "right"
	share_style.text_vertical_alignment = "center"
	share_style.text_color = Color.ui_hud_green_light(255, true)

	row_definitions[#row_definitions + 1] = {
		name_id = "row_name_" .. i,
		name_style = name_style,
		bar_style = bar_style,
		bar_bg_style = bar_bg_style,
		damage_value_style = damage_value_style,
		kills_style = kills_style,
		share_style = share_style,
	}
end

local widget_definitions = {
	combat_meter_background = background_widget,
	header_row = header_row_widget,
}

for i, row in ipairs(row_definitions) do
	widget_definitions[row.name_id] = UIWidget.create_definition({
		{
			pass_type = "rect",
			style_id = "bar_bg",
			style = row.bar_bg_style,
		},
		{
			pass_type = "rect",
			style_id = "bar_fill",
			style = row.bar_style,
		},
		{
			pass_type = "text",
			value_id = "name_text",
			value = "",
			style = row.name_style,
		},
		{
			pass_type = "text",
			value_id = "damage_text",
			value = "",
			style = row.damage_value_style,
		},
		{
			pass_type = "text",
			value_id = "kills_text",
			value = "",
			style = row.kills_style,
		},
		{
			pass_type = "text",
			value_id = "share_text",
			value = "",
			style = row.share_style,
		},
	}, "combat_meter_panel")
end

return {
	scenegraph_definition = scenegraph_definition,
	widget_definitions = widget_definitions,
	row_definitions = row_definitions,
	max_rows = max_rows,
}
