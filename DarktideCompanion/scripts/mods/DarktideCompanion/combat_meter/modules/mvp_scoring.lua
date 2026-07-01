local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### MvpScoring #####################################################################################################
-- ####################################################################################################################
-- Computes a normalized weighted score per player from raw StatTracker stats, determines the
-- match MVP and the player who "needs to pick it up", and generates short coaching tips.

local MvpScoring = {}

-- Weights are intentionally simple and transparent: offense matters most, but survivability
-- and team support are rewarded too so a glass-cannon that dies constantly isn't auto-MVP.
-- `weighted_damage` and `threat_score` already bake in a bonus for hurting/killing specials,
-- elites and bosses (see stat_tracker.threat_multiplier), so raw damage/kills are weighted
-- lightly here and the threat-scaled versions carry most of the offensive credit.
local WEIGHTS = {
	damage_dealt = 0.4,
	weighted_damage = 0.8,
	special_damage = 0.4,
	boss_damage = 0.6,
	kills = 1.5,
	threat_score = 6,
	special_kills = 3,
	boss_kills = 10,
	assists = 2,
	weakspot_hits = 1.5,
	critical_hits = 1,
	attacks_blocked = 1,
	revives_given = 6,
	allies_rescued = 6,
	damage_taken = -0.3,
	downs = -15,
}

local function normalize(values)
	local max_value = 0
	for _, v in pairs(values) do
		if v > max_value then
			max_value = v
		end
	end
	if max_value <= 0 then
		return values
	end
	local normalized = {}
	for account_id, v in pairs(values) do
		normalized[account_id] = v / max_value
	end
	return normalized
end

-- Build a table of { [stat_key] = { [account_id] = raw_value } } across the whole party,
-- normalize each stat independently to 0..1, then apply weights. This ensures no single
-- lopsided stat (e.g. one player racking up 50k damage while everyone dies) totally
-- dominates the score in a way that misrepresents overall contribution.
function MvpScoring.compute(stat_tracker)
	local account_ids = {}
	for _, account_id in ipairs(stat_tracker.player_order) do
		if stat_tracker.players[account_id] then
			account_ids[#account_ids + 1] = account_id
		end
	end

	local per_stat_values = {}
	for stat_key in pairs(WEIGHTS) do
		per_stat_values[stat_key] = {}
		for _, account_id in ipairs(account_ids) do
			per_stat_values[stat_key][account_id] = stat_tracker.players[account_id][stat_key] or 0
		end
	end

	local normalized = {}
	for stat_key, values in pairs(per_stat_values) do
		normalized[stat_key] = normalize(values)
	end

	local scores = {}
	for _, account_id in ipairs(account_ids) do
		local score = 0
		for stat_key, weight in pairs(WEIGHTS) do
			score = score + (normalized[stat_key][account_id] or 0) * weight
		end
		-- Keep scores positive and readable (0-100 scale, roughly).
		scores[account_id] = math.max(0, score) * 10
	end

	local mvp_id, mvp_score = nil, -math.huge
	local low_id, low_score = nil, math.huge
	for _, account_id in ipairs(account_ids) do
		local s = scores[account_id]
		if s > mvp_score then
			mvp_score = s
			mvp_id = account_id
		end
		if s < low_score then
			low_score = s
			low_id = account_id
		end
	end

	-- Don't flag anyone as "needs to pick it up" in a 1-2 player group or if scores are basically tied.
	if #account_ids < 3 or (mvp_id and low_id and mvp_id == low_id) then
		low_id = nil
	end

	return {
		account_ids = account_ids,
		scores = scores,
		mvp_id = mvp_id,
		low_id = low_id,
	}
end

-- Generate a short list of tip localization keys for a given player based on how their
-- individual stats compare to the party average.
function MvpScoring.generate_tips(stat_tracker, account_id, result)
	local tips = {}
	local stats = stat_tracker.players[account_id]
	if not stats then
		return tips
	end

	local account_ids = result.account_ids
	local num_players = math.max(1, #account_ids)

	local function average(key)
		local total = 0
		for _, id in ipairs(account_ids) do
			total = total + (stat_tracker.players[id][key] or 0)
		end
		return total / num_players
	end

	local avg_damage = average("damage_dealt")
	local avg_damage_taken = average("damage_taken")
	local avg_blocks = average("attacks_blocked")
	local avg_kills = average("kills")
	local avg_revives = average("revives_given")
	local avg_special_damage = average("special_damage") + average("boss_damage")

	-- Explicit standing callout ("you finished 2nd of 4"), independent of the MVP/low-scorer
	-- highlights, so every player gets a clear, unambiguous answer to "where do I stand?".
	do
		local ordered_ids = {}
		for _, id in ipairs(account_ids) do
			ordered_ids[#ordered_ids + 1] = id
		end
		table.sort(ordered_ids, function(a, b)
			return (result.scores[a] or 0) > (result.scores[b] or 0)
		end)
		for rank, id in ipairs(ordered_ids) do
			if id == account_id then
				tips[#tips + 1] = { key = "tip_your_rank", args = { rank, num_players } }
				break
			end
		end
	end

	if account_id == result.mvp_id then
		tips[#tips + 1] = "tip_mvp"
	end

	if avg_damage > 0 and stats.damage_dealt < avg_damage * 0.6 then
		tips[#tips + 1] = "tip_low_damage"
	end

	if avg_damage_taken > 0 and stats.damage_taken > avg_damage_taken * 1.5 then
		tips[#tips + 1] = "tip_high_damage_taken"
	end

	if avg_blocks > 0 and stats.attacks_blocked < avg_blocks * 0.4 then
		tips[#tips + 1] = "tip_low_blocks"
	end

	if stats.downs >= 3 then
		tips[#tips + 1] = "tip_many_downs"

		-- Call out the specific enemy type that keeps downing this player, mirroring the
		-- "death recap" style breakdowns popularized by mods like CombatStats.
		local worst_cause, worst_count = nil, 0
		for breed_name, count in pairs(stats.down_causes or {}) do
			if count > worst_count then
				worst_count = count
				worst_cause = breed_name
			end
		end
		if worst_cause and worst_count >= 2 then
			tips[#tips + 1] = { key = "tip_recurring_death_cause", args = { worst_cause } }
		end
	end

	if avg_revives > 0 and stats.revives_given < avg_revives * 0.5 and num_players > 1 then
		tips[#tips + 1] = "tip_low_revives"
	end

	if avg_kills > 0 and stats.kills < avg_kills * 0.6 then
		tips[#tips + 1] = "tip_low_kills"
	end

	local player_special_damage = (stats.special_damage or 0) + (stats.boss_damage or 0)
	if avg_special_damage > 0 and player_special_damage < avg_special_damage * 0.5 then
		tips[#tips + 1] = "tip_low_special_damage"
	end

	-- "tip_your_rank" is always present, so use tip count <= 1 (just the rank callout, no actual
	-- critique) to decide whether to add the generic "solid performance" pat on the back.
	if #tips <= 1 then
		tips[#tips + 1] = "tip_good_job"
	end

	return tips
end

return MvpScoring
