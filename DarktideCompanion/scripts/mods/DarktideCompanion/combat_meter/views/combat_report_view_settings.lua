local mod = get_mod("DarktideCompanion")

local combat_report_view_settings = {
	panel_size = { 1000, 640 },
	row_height = 34,
	header_height = 40,
	column_widths = {
		name = 210,
		damage = 100,
		share = 80,
		kills = 80,
		damage_taken = 100,
		downs = 70,
		revives = 80,
		score = 90,
	},
	tips_panel_width = 320,
}

return settings("CombatReportViewSettings", combat_report_view_settings)
