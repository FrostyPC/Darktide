local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### BuildParser ####################################################################################################
-- ####################################################################################################################
-- Normalizes provider-specific build JSON into a single canonical shape the applier module can
-- consume regardless of which site the build came from:
--
--   {
--     archetype = "veteran" | "zealot" | "psyker" | "ogryn" | "arbites" | "hive_scum" | "skitarii",
--     talent_node_tiers = { [widget_name] = tier, ... },
--     specialization_node_tiers = { [widget_name] = tier, ... } (may be empty),
--     weapons = {
--       { slot = "slot_primary", weapon_template = "...", blessings = {...}, perks = {...} },
--       { slot = "slot_secondary", ... },
--     },
--     curios = { { slot = "slot_curio_1", perks = {...} }, ... },
--   }
--
-- Every provider gets its own `parse_<provider_id>` function below. Add a new one, plus a
-- matching entry in build_fetcher.PROVIDERS, to support another site.

local BuildParser = {}

-- ####################################################################################################################
-- ##### gameslantern.com ###############################################################################################
-- ####################################################################################################################
-- Best-effort mapping of gameslantern's build export shape. Their build editor stores talent
-- selections as a list of selected node identifiers per tree, and equipment as a list of
-- slot/template/perk/blessing entries. Field names below follow their public build-editor exports
-- as of this writing; if the site changes its schema this function is the only thing that needs
-- to be updated.
function BuildParser.parse_gameslantern(data)
	local build = {
		archetype = data.archetype or data.class,
		talent_node_tiers = {},
		specialization_node_tiers = {},
		weapons = {},
		curios = {},
	}

	local talents = data.talents or data.talentNodes or {}
	for _, entry in ipairs(talents) do
		local widget_name = entry.node or entry.widget_name or entry.id
		local tier = entry.tier or entry.points or 1
		if widget_name then
			build.talent_node_tiers[widget_name] = tier
		end
	end

	local specialization = data.specializationTalents or data.keystoneTalents or {}
	for _, entry in ipairs(specialization) do
		local widget_name = entry.node or entry.widget_name or entry.id
		local tier = entry.tier or entry.points or 1
		if widget_name then
			build.specialization_node_tiers[widget_name] = tier
		end
	end

	local equipment = data.equipment or data.loadout or {}
	for _, entry in ipairs(equipment) do
		local slot = entry.slot or entry.slotId
		if slot then
			if slot == "slot_curio_1" or slot == "slot_curio_2" or slot == "slot_curio_3"
				or (entry.itemType == "curio") then
				build.curios[#build.curios + 1] = {
					slot = slot,
					perks = entry.perks or {},
				}
			else
				build.weapons[#build.weapons + 1] = {
					slot = slot,
					weapon_template = entry.template or entry.weaponTemplate or entry.masterId,
					rarity = entry.rarity,
					perks = entry.perks or {},
					blessings = entry.blessings or {},
				}
			end
		end
	end

	return build
end

BuildParser.PARSERS = {
	gameslantern = BuildParser.parse_gameslantern,
}

-- `provider_id` comes from build_fetcher.detect_provider(url).id
function BuildParser.parse(provider_id, data)
	local parser = BuildParser.PARSERS[provider_id]
	if not parser then
		return nil, mod:localize("error_unsupported_site")
	end

	local ok, result = pcall(parser, data)
	if not ok then
		mod:error("(BuildImporter) parse failed for provider %s: %s", tostring(provider_id), tostring(result))
		return nil, mod:localize("error_parse_failed")
	end

	if not result.archetype then
		return nil, mod:localize("error_parse_failed")
	end

	return result, nil
end

return BuildParser
