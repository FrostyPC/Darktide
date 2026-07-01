-- Localization strings for the Combat Meter feature module. Merged into the mega-mod's
-- central DarktideCompanion_localization.lua table.
return {
	-- Options
	setting_group_combat_meter = {
		en = "Combat Meter",
	},
	setting_combat_meter_show_overlay = {
		en = "Show live combat overlay",
	},
	setting_combat_meter_show_overlay_tooltip = {
		en = "Toggle the real-time damage/kill meter overlay during missions.",
	},
	setting_combat_meter_overlay_metric = {
		en = "Overlay primary metric",
	},
	setting_overlay_metric_damage = {
		en = "Damage Dealt",
	},
	setting_overlay_metric_kills = {
		en = "Kills",
	},
	setting_overlay_metric_dps = {
		en = "DPS",
	},
	setting_combat_meter_show_end_report = {
		en = "Show end-of-mission report",
	},
	setting_combat_meter_show_end_report_tooltip = {
		en = "Automatically opens the Combat Meter report screen when a mission ends.",
	},
	setting_combat_meter_show_tips = {
		en = "Show performance tips",
	},
	setting_combat_meter_show_tips_tooltip = {
		en = "Include personalized tips and breakdowns in the end-of-mission report.",
	},
	setting_combat_meter_toggle_overlay = {
		en = "Toggle Combat Meter overlay",
	},
	setting_combat_meter_open_report = {
		en = "Open Combat Meter report",
	},

	-- HUD
	hud_dps = {
		en = "DPS",
	},
	hud_kills = {
		en = "KILLS",
	},
	hud_damage = {
		en = "DMG",
	},

	-- Report view
	report_view_display_name = {
		en = "Combat Meter Report",
	},
	report_title = {
		en = "MISSION REPORT",
	},
	report_mvp = {
		en = "MVP",
	},
	report_needs_work = {
		en = "NEEDS TO PICK IT UP",
	},
	report_column_player = {
		en = "OPERATIVE",
	},
	report_column_damage = {
		en = "DAMAGE",
	},
	report_column_kills = {
		en = "KILLS",
	},
	report_column_damage_taken = {
		en = "DMG TAKEN",
	},
	report_column_downs = {
		en = "DOWNS",
	},
	report_column_revives = {
		en = "REVIVES",
	},
	report_column_assists = {
		en = "ASSISTS",
	},
	report_column_score = {
		en = "SCORE",
	},
	report_tips_header = {
		en = "COACHING TIPS",
	},
	report_close = {
		en = "Close",
	},

	-- Tips
	tip_low_damage = {
		en = "Your damage output was low compared to the team. Focus on landing weakspot hits and using your combat ability more often on packed enemy groups.",
	},
	tip_high_damage_taken = {
		en = "You took a lot of damage this run. Consider blocking/dodging more, using cover, and avoiding melee trades with elites when your health is low.",
	},
	tip_low_blocks = {
		en = "You blocked very few attacks. Blocking or dodging incoming melee hits will reduce your damage taken significantly.",
	},
	tip_many_downs = {
		en = "You were downed multiple times. Try to stay in coherency with the team and retreat to heal before you're critical.",
	},
	tip_low_revives = {
		en = "You revived teammates less than others. Try to prioritize reviving downed allies quickly and safely.",
	},
	tip_low_kills = {
		en = "Your kill count was low. Prioritize finishing off staggered or low-health enemies before moving on.",
	},
	tip_low_special_damage = {
		en = "You dealt relatively little damage to specials and elites. Prioritize disablers (hounds, mutants, trappers) and other high-threat targets over trash when they appear.",
	},
	-- Awards (inspired by Scoreboard II's per-category awards)
	award_sharpshooter = { en = "Sharpshooter" },
	award_sharpshooter_desc = { en = "Most weakspot hits" },
	award_executioner = { en = "Executioner" },
	award_executioner_desc = { en = "Most kills" },
	award_specialist_hunter = { en = "Specialist Hunter" },
	award_specialist_hunter_desc = { en = "Most special/elite kills" },
	award_giant_slayer = { en = "Giant Slayer" },
	award_giant_slayer_desc = { en = "Most boss/monstrosity damage" },
	award_guardian_angel = { en = "Guardian Angel" },
	award_guardian_angel_desc = { en = "Most revives given" },
	award_shield_wall = { en = "Shield Wall" },
	award_shield_wall_desc = { en = "Most attacks blocked" },
	award_punching_bag = { en = "Punching Bag" },
	award_punching_bag_desc = { en = "Most damage taken" },
	award_glass_cannon = { en = "Glass Cannon" },
	award_glass_cannon_desc = { en = "Most times downed" },

	-- Mission history (inspired by VT2 Scoreboard / Scoreboard II's recent-history feature)
	history_view_title = { en = "MISSION HISTORY" },
	history_open_button = { en = "History" },
	history_clear_button = { en = "Clear History" },
	history_empty = { en = "No missions recorded yet. Finish a mission to start building your history." },

	tip_your_rank = {
		en = "You finished #%d of %d in the squad this run.",
	},
	tip_recurring_death_cause = {
		en = "Watch out for %s specifically - it downed you more than once this run. Consider dealing with it at range or with your ability before it closes in.",
	},
	tip_good_job = {
		en = "Solid performance this run! Keep focusing on weakspots and staying in coherency to push even further.",
	},
	tip_mvp = {
		en = "You were the MVP this run! Great work carrying the team.",
	},
}
