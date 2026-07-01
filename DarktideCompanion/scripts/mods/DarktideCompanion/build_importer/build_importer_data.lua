-- Options widget definitions for the Build Importer feature. Merged into
-- DarktideCompanion_data.lua's options tree under the "Build Importer" group.
return {
	{
		setting_id = "group_build_importer",
		type = "group",
		sub_widgets = {
			{
				setting_id = "build_importer_open",
				type = "keybind",
				default_value = { "f9" },
				keybind_trigger = "pressed",
				keybind_type = "function_call",
				function_name = "build_importer_keybind_open",
			},
		},
	},
}
