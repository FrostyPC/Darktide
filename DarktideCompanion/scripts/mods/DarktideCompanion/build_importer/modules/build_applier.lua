local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### BuildApplier ###################################################################################################
-- ####################################################################################################################
-- Takes a canonical build table (see build_parser.lua) and applies it to the player's currently
-- selected character:
--   1. Reset the talent tree(s) to base (all points refunded).
--   2. Apply the imported talent node selections via Managers.data_service.talents:set_talents_v2.
--   3. For each weapon/curio slot in the build, search the player's OWNED gear for the closest
--      match (same weapon template, then best rarity/perk/blessing match) and equip it via
--      Managers.data_service.profiles:equip_items_in_slots.
--
-- HARD LIMITATION (by design, not a bug): this can only equip gear the player already owns. The
-- backend has no "craft me this exact roll" endpoint reachable from a mod in a way that's safe or
-- supported, so if the account doesn't own a matching weapon/perk/blessing combo, that slot is
-- skipped and reported to the player instead of silently failing.

local BuildApplier = {}

local TalentLayoutParser = mod:original_require("scripts/ui/views/talent_builder_view/utilities/talent_layout_parser")
local Archetypes = mod:original_require("scripts/settings/archetype/archetypes")

-- ####################################################################################################################
-- ##### Talent reset + apply ##########################################################################################
-- ####################################################################################################################

local function build_layout_info(archetype, layout_key, node_tiers)
	local layout_file_path = archetype[layout_key]
	if not layout_file_path then
		return nil
	end
	local layout = mod:original_require(layout_file_path)
	return {
		layout = layout,
		node_tiers = node_tiers or {},
	}
end

-- Resets a player's talents to an empty selection (equivalent to refunding every point), then
-- immediately applies the new node_tiers from the imported build. Doing the reset first mirrors
-- what the user asked for explicitly ("doing talent tree resets first then applying the new
-- build's talents") and avoids leftover points from the previous build blocking mutually
-- exclusive nodes in the new one.
function BuildApplier.apply_talents(player, profile, build)
	local archetype = profile.archetype
	local empty_talent_info = build_layout_info(archetype, "talent_layout_file_path", {})
	local empty_spec_info = build_layout_info(archetype, "specialization_talent_layout_file_path", {})

	local talents_service = Managers.data_service.talents

	local reset_promise = talents_service:set_talents_v2(player, empty_talent_info, empty_spec_info)

	return reset_promise:next(function()
		local talent_info = build_layout_info(archetype, "talent_layout_file_path", build.talent_node_tiers)
		local spec_info = build_layout_info(archetype, "specialization_talent_layout_file_path", build.specialization_node_tiers)

		return talents_service:set_talents_v2(player, talent_info, spec_info)
	end)
end

-- ####################################################################################################################
-- ##### Gear matching + equip #########################################################################################
-- ####################################################################################################################

-- Score how well an owned inventory item matches a requested build entry. Higher is better.
-- Weapon template match is required (returns -1 / "no match" otherwise); rarity/perk/blessing
-- overlap add bonus points so that among several owned copies of the same weapon we pick the one
-- closest to what the build actually wants.
local function score_item_match(item, entry)
	if not item or not entry.weapon_template then
		return -1
	end
	if item.name ~= entry.weapon_template and item.weapon_template ~= entry.weapon_template then
		return -1
	end

	local score = 10

	if entry.rarity and item.rarity == entry.rarity then
		score = score + 3
	end

	local item_perks = item.perks or {}
	local item_blessings = item.blessings or item.traits or {}

	for _, wanted_perk in ipairs(entry.perks or {}) do
		for _, owned_perk in pairs(item_perks) do
			local owned_name = type(owned_perk) == "table" and (owned_perk.name or owned_perk.id) or owned_perk
			if owned_name == wanted_perk then
				score = score + 2
			end
		end
	end

	for _, wanted_blessing in ipairs(entry.blessings or {}) do
		for _, owned_blessing in pairs(item_blessings) do
			local owned_name = type(owned_blessing) == "table" and (owned_blessing.name or owned_blessing.id) or owned_blessing
			if owned_name == wanted_blessing then
				score = score + 2
			end
		end
	end

	return score
end

-- Finds the best-matching owned gear_id for a build entry out of the full inventory table
-- (gear_id -> item_instance, as returned by GearService.fetch_inventory).
local function find_best_match(inventory, entry)
	local best_gear_id, best_score = nil, -1
	for gear_id, item in pairs(inventory) do
		local score = score_item_match(item, entry)
		if score > best_score then
			best_score = score
			best_gear_id = gear_id
		end
	end
	if best_score < 0 then
		return nil
	end
	return best_gear_id
end

-- Equips every weapon/curio slot from the build that has a matching owned item. Returns a promise
-- resolving to a report table: { equipped = { slot, ... }, missing = { slot, ... } }.
function BuildApplier.apply_gear(character_id, build)
	local gear_service = Managers.data_service.gear
	local profiles_service = Managers.data_service.profiles

	return gear_service:fetch_inventory(character_id):next(function(inventory)
		local report = { equipped = {}, missing = {} }
		local gear_ids_by_slot = {}

		local all_entries = {}
		for _, weapon in ipairs(build.weapons or {}) do
			all_entries[#all_entries + 1] = weapon
		end
		for _, curio in ipairs(build.curios or {}) do
			all_entries[#all_entries + 1] = curio
		end

		for _, entry in ipairs(all_entries) do
			local gear_id = find_best_match(inventory, entry)
			if gear_id then
				gear_ids_by_slot[entry.slot] = gear_id
				report.equipped[#report.equipped + 1] = entry.slot
			else
				report.missing[#report.missing + 1] = entry.slot
			end
		end

		if table.is_empty(gear_ids_by_slot) then
			return report
		end

		return profiles_service:equip_items_in_slots(character_id, gear_ids_by_slot, {}):next(function()
			return report
		end)
	end)
end

-- ####################################################################################################################
-- ##### Entry point ####################################################################################################
-- ####################################################################################################################

-- Applies a full build (talents + gear) to the given player/profile/character. Returns a promise
-- resolving to a summary report: { equipped = {...}, missing = {...} }.
function BuildApplier.apply(player, profile, character_id, build)
	return BuildApplier.apply_talents(player, profile, build):next(function()
		return BuildApplier.apply_gear(character_id, build)
	end)
end

return BuildApplier
