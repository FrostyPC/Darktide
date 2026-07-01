local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### MissionHistory #################################################################################################
-- ####################################################################################################################
-- Persists a rolling log of past mission summaries to disk (via mod:set, same DMF-managed local
-- settings storage everything else in this mod uses), so players can look back at recent runs -
-- not just the one that just ended. Inspired by the "recent history" build-inspection feature in
-- Scoreboard II, generalized here to a simple summary log rather than full per-item loadouts
-- (which would be considerably heavier to store/serialize reliably).

local MissionHistory = {}

local MAX_ENTRIES = 20
local SETTING_ID = "combat_meter_mission_history"

-- Builds a lightweight summary entry from the current StatTracker + MvpScoring result. Only
-- simple serializable values (numbers/strings) are stored, per DMF's settings serialization
-- rules (see DMF core/settings.lua: "table (array-like and map-like, but not mixed)").
function MissionHistory.build_entry(stat_tracker, mvp_result)
	local players = {}
	for _, account_id in ipairs(stat_tracker.player_order) do
		local stats = stat_tracker.players[account_id]
		if stats then
			players[#players + 1] = {
				name = stats.name or "?",
				damage = math.floor(stats.damage_dealt or 0),
				kills = stats.kills or 0,
				score = math.floor(mvp_result.scores[account_id] or 0),
				is_mvp = account_id == mvp_result.mvp_id,
			}
		end
	end

	table.sort(players, function(a, b)
		return a.score > b.score
	end)

	return {
		timestamp = os.time(),
		duration_seconds = math.floor(stat_tracker.elapsed_time()),
		player_count = #players,
		players = players,
	}
end

-- Appends a new entry to the stored history, trimming to MAX_ENTRIES (oldest dropped first).
function MissionHistory.record(stat_tracker, mvp_result)
	if not next(stat_tracker.players) then
		return
	end

	local entry = MissionHistory.build_entry(stat_tracker, mvp_result)
	local history = mod:get(SETTING_ID) or {}

	table.insert(history, 1, entry)
	while #history > MAX_ENTRIES do
		table.remove(history, #history)
	end

	mod:set(SETTING_ID, history, false)
end

-- Returns the stored history, most recent first.
function MissionHistory.get_all()
	return mod:get(SETTING_ID) or {}
end

function MissionHistory.clear()
	mod:set(SETTING_ID, {}, false)
end

return MissionHistory
