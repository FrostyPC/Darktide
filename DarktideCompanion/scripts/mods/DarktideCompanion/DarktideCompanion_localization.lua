-- Central localization table for the DarktideCompanion mega-mod. Individual feature modules
-- (combat_meter, build_importer, ...) each keep their own localization file next to their code;
-- this file just merges them all into the single table the DMF loader expects.
local mod_name = "DarktideCompanion"

local mod = get_mod("DarktideCompanion")

local combat_meter_localization = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/combat_meter_localization")
local build_importer_localization = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/build_importer_localization")
local omnissiah_link_localization = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/omnissiah_link_localization")
local field_assistance_localization = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/field_assistance/field_assistance_localization")

local localization = {
	mod_name = {
		en = "Darktide Companion",
	},
	mod_description = {
		en = "All-in-one companion mod: combat meter, build importer, Omnissiah AI, and opt-in field assistance for firing, companions, minigames, and Havoc.",
	},
}

local function merge_into(destination, source)
	for key, value in pairs(source) do
		destination[key] = value
	end
end

merge_into(localization, combat_meter_localization)
merge_into(localization, build_importer_localization)
merge_into(localization, omnissiah_link_localization)
merge_into(localization, field_assistance_localization)

return localization
