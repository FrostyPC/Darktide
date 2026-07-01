local mod = get_mod("DarktideCompanion")

-- Central options schema for the DarktideCompanion mega-mod. Each feature module contributes its
-- own list of option widgets (see combat_meter/combat_meter_data.lua and
-- build_importer/build_importer_data.lua); this file just concatenates them under one mod entry
-- in the DMF options menu.
local combat_meter_widgets = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/combat_meter_data")
local build_importer_widgets = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/build_importer_data")
local omnissiah_link_widgets = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/omnissiah_link_data")
local field_assistance_widgets = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/field_assistance/field_assistance_data")

local widgets = {}

local function append_all(destination, source)
	for _, widget in ipairs(source) do
		destination[#destination + 1] = widget
	end
end

append_all(widgets, combat_meter_widgets)
append_all(widgets, build_importer_widgets)
append_all(widgets, omnissiah_link_widgets)
append_all(widgets, field_assistance_widgets)

return {
	name = mod:localize("mod_name"),
	description = mod:localize("mod_description"),
	is_togglable = true,
	options = {
		widgets = widgets,
	},
}
