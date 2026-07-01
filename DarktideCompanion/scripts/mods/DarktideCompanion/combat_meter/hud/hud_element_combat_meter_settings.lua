local mod = get_mod("DarktideCompanion")

local combat_meter_settings = {
	-- Wide enough for: name | damage bar+number | kills | % of team damage.
	panel_size = { 380, 210 },
	row_height = 22,
	header_height = 26,
	max_rows = 6,
	bar_max_width = 110,
	position = { -60, -60, 0 },
}

return settings("CombatMeterHudSettings", combat_meter_settings)
