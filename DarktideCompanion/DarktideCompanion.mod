return {
	run = function()
		fassert(rawget(_G, "new_mod"), "`DarktideCompanion` encountered an error loading the Darktide Mod Framework.")

		new_mod("DarktideCompanion", {
			mod_script       = "DarktideCompanion/scripts/mods/DarktideCompanion/DarktideCompanion",
			mod_data         = "DarktideCompanion/scripts/mods/DarktideCompanion/DarktideCompanion_data",
			mod_localization = "DarktideCompanion/scripts/mods/DarktideCompanion/DarktideCompanion_localization",
		})
	end,
	packages = {},
}
