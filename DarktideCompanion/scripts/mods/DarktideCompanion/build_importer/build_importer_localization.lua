-- Localization strings for the Build Importer feature module. Merged into the mega-mod's
-- central DarktideCompanion_localization.lua table.
return {
	setting_group_build_importer = {
		en = "Build Importer",
	},
	setting_build_importer_open = {
		en = "Open Build Importer",
	},

	importer_view_display_name = {
		en = "Build Importer",
	},
	importer_open_button = {
		en = "Import Build",
	},
	importer_url_placeholder = {
		en = "Paste build URL here...",
	},
	importer_instructions = {
		en = "Paste a link to a supported build-planner page (e.g. darktide.gameslantern.com/build/...) and click Import.",
	},
	importer_import_button = {
		en = "Import",
	},
	importer_close_button = {
		en = "Close",
	},
	importer_status_fetching = {
		en = "Fetching build...",
	},
	importer_status_parsing = {
		en = "Reading build data...",
	},
	importer_status_applying = {
		en = "Resetting talents and applying build...",
	},
	importer_status_done = {
		en = "Build applied! Talents and all matched gear have been equipped.",
	},
	importer_status_done_partial = {
		en = "Build applied. Talents are set, but some gear could not be matched",
	},
	importer_missing_gear_suffix = {
		en = "slots skipped - you may not own a matching item)",
	},

	error_no_url = {
		en = "Please paste a build URL first.",
	},
	error_unsupported_site = {
		en = "This site isn't supported yet. Supported: darktide.gameslantern.com",
	},
	error_no_build_id = {
		en = "Couldn't find a build ID in that URL.",
	},
	error_bad_response = {
		en = "The build site returned an unexpected response.",
	},
	error_network = {
		en = "Couldn't reach the build site. Check your connection and try again.",
	},
	error_parse_failed = {
		en = "Couldn't read that build's data. The site's format may have changed.",
	},
	error_no_player = {
		en = "Couldn't find your active character. Make sure a character is selected.",
	},
	error_apply_failed = {
		en = "Something went wrong applying the build. Your talents/gear may be partially changed.",
	},
}
