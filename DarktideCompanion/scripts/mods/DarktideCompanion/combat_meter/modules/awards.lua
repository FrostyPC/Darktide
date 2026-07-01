local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### Awards #########################################################################################################
-- ####################################################################################################################
-- Fun, categorical end-of-mission "awards" - one player is crowned in each category based on
-- their StatTracker stats. Inspired by Scoreboard II's awards feature: rather than a single
-- MVP/score number, this highlights *specific* things different players were best at, so
-- everyone gets a moment even if they didn't have the top overall score.

local Awards = {}

-- Each award: a stat key to rank by, a minimum value to qualify (so e.g. "Guardian Angel" isn't
-- handed out to someone with 0 revives just because they had the most out of a field of zeros),
-- and localization keys for the title/description.
local AWARD_DEFINITIONS = {
	{ id = "sharpshooter", stat = "weakspot_hits", min_value = 3, title_key = "award_sharpshooter", desc_key = "award_sharpshooter_desc" },
	{ id = "executioner", stat = "kills", min_value = 10, title_key = "award_executioner", desc_key = "award_executioner_desc" },
	{ id = "specialist_hunter", stat = "special_kills", min_value = 2, title_key = "award_specialist_hunter", desc_key = "award_specialist_hunter_desc" },
	{ id = "giant_slayer", stat = "boss_damage", min_value = 1, title_key = "award_giant_slayer", desc_key = "award_giant_slayer_desc" },
	{ id = "guardian_angel", stat = "revives_given", min_value = 2, title_key = "award_guardian_angel", desc_key = "award_guardian_angel_desc" },
	{ id = "shield_wall", stat = "attacks_blocked", min_value = 5, title_key = "award_shield_wall", desc_key = "award_shield_wall_desc" },
	{ id = "punching_bag", stat = "damage_taken", min_value = 1, title_key = "award_punching_bag", desc_key = "award_punching_bag_desc" },
	{ id = "glass_cannon", stat = "downs", min_value = 2, title_key = "award_glass_cannon", desc_key = "award_glass_cannon_desc" },
}

-- Computes the winner of each award category for the current mission. Returns an ordered list of
-- { title_key, desc_key, account_id, player_name, value } - only categories with a qualifying
-- winner are included. A player can win more than one award.
function Awards.compute(stat_tracker)
	local results = {}

	for _, def in ipairs(AWARD_DEFINITIONS) do
		local winner_id, winner_value = nil, -math.huge
		for _, account_id in ipairs(stat_tracker.player_order) do
			local stats = stat_tracker.players[account_id]
			if stats then
				local value = stats[def.stat] or 0
				if value > winner_value then
					winner_value = value
					winner_id = account_id
				end
			end
		end

		if winner_id and winner_value >= def.min_value then
			results[#results + 1] = {
				title_key = def.title_key,
				desc_key = def.desc_key,
				account_id = winner_id,
				player_name = stat_tracker.players[winner_id].name,
				value = winner_value,
			}
		end
	end

	return results
end

return Awards
