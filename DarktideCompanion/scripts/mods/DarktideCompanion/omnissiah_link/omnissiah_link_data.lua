-- Options widget definitions for the "Connect to The Omnissiah" AI feature. Merged into
-- DarktideCompanion_data.lua's options tree under the "Connect to The Omnissiah" group.
--
-- NOTE: the actual API key / model / custom endpoint fields are intentionally NOT exposed as
-- options-menu "text_input" widgets here. Only checkbox/dropdown/keybind widget types are
-- reliably supported for a mod's own options list across DMF versions; free-text entry is
-- instead handled inside the Omnissiah view itself (omnissiah_link/views/omnissiah_view.lua),
-- using the same terminal-styled text input used by the Build Importer dialog. See the "Setup"
-- section of that view, and the README, for the full walkthrough.
return {
	{
		setting_id = "group_omnissiah_link",
		type = "group",
		sub_widgets = {
			{
				setting_id = "omnissiah_provider",
				type = "dropdown",
				default_value = 1,
				options = {
					{ text = "omnissiah_provider_claude", value = 1 },
					{ text = "omnissiah_provider_openai", value = 2 },
					{ text = "omnissiah_provider_deepseek", value = 3 },
					{ text = "omnissiah_provider_custom", value = 4 },
				},
			},
			{
				setting_id = "omnissiah_auto_offer",
				type = "checkbox",
				default_value = false,
			},
			{
				setting_id = "omnissiah_open",
				type = "keybind",
				default_value = { "f10" },
				keybind_trigger = "pressed",
				keybind_type = "function_call",
				function_name = "omnissiah_link_keybind_open",
			},
		},
	},
}
