-- Options widget definitions for the Combat Meter feature. These are merged into
-- DarktideCompanion_data.lua's options tree under the "Combat Meter" group.
-- Setting ids are prefixed with combat_meter_ to avoid collisions with other feature modules.
return {
	{
		setting_id = "group_combat_meter",
		type = "group",
		sub_widgets = {
			{
				setting_id = "combat_meter_show_overlay",
				type = "checkbox",
				default_value = true,
			},
			{
				setting_id = "combat_meter_overlay_metric",
				type = "dropdown",
				default_value = 1,
				options = {
					{ text = "setting_overlay_metric_damage", value = 1 },
					{ text = "setting_overlay_metric_dps", value = 2 },
					{ text = "setting_overlay_metric_kills", value = 3 },
				},
			},
			{
				setting_id = "combat_meter_toggle_overlay",
				type = "keybind",
				default_value = { "f7" },
				keybind_trigger = "pressed",
				keybind_type = "function_call",
				function_name = "combat_meter_keybind_toggle_overlay",
			},
			{
				setting_id = "combat_meter_show_end_report",
				type = "checkbox",
				default_value = true,
			},
			{
				setting_id = "combat_meter_show_tips",
				type = "checkbox",
				default_value = true,
			},
			{
				setting_id = "combat_meter_open_report",
				type = "keybind",
				default_value = { "f8" },
				keybind_trigger = "pressed",
				keybind_type = "function_call",
				function_name = "combat_meter_keybind_open_report",
			},
		},
	},
}
