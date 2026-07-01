local mod = get_mod("DarktideCompanion")

local mission_history_view_settings = {
	panel_size = { 720, 560 },
	row_height = 28,
	max_visible_missions = 10,
	max_players_per_row = 4,
}

return settings("MissionHistoryViewSettings", mission_history_view_settings)
