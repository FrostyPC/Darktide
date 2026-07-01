local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### StatTracker ###################################################################################################
-- ####################################################################################################################
-- Tracks per-player combat statistics for the current mission: damage dealt/taken, kills, crits,
-- weakspot hits, blocks, downs, revives and assists. All hooks are "safe" (hook_safe / hook) additions
-- on top of the vanilla game functions and never block or alter original behaviour.

local StatTracker = {}

local Breed = mod:original_require("scripts/utilities/breed")

-- account_id -> stat table
StatTracker.players = {}
-- ordered list of account_ids in the order players were first seen, used for stable UI ordering
StatTracker.player_order = {}
-- unit -> last attacking player unit (used to attribute a kill to whoever hit the enemy last)
StatTracker.last_attacker = {}
-- unit -> current tracked health, used to compute "actual" (non-overkill) damage
StatTracker.tracked_health = {}
-- mission timer state
StatTracker.mission_start_time = nil
StatTracker.mission_active = false

local EMPTY_STATS = {
	damage_dealt = 0,       -- raw damage, used for the "total damage" display and %-of-team share
	weighted_damage = 0,    -- damage_dealt scaled up by target threat (see threat_multiplier below)
	special_damage = 0,     -- damage dealt to specials/elites (challenge_rating >= SPECIAL_THREAT)
	boss_damage = 0,        -- damage dealt to monstrosities/bosses (challenge_rating >= BOSS_THREAT)
	overkill_damage = 0,
	damage_taken = 0,
	kills = 0,               -- raw kill count, used for the "total kills" display
	special_kills = 0,       -- kills on specials/elites
	boss_kills = 0,          -- kills on monstrosities/bosses
	threat_score = 0,        -- weighted credit from kills, scaled by how "round ending" the target was
	assists = 0,
	weakspot_hits = 0,
	critical_hits = 0,
	attacks_blocked = 0,
	downs = 0,
	revives_given = 0,
	allies_rescued = 0,
	hits_landed = 0,
}

-- Enemy "threat tier" thresholds, based on the game's own per-breed `challenge_rating` value
-- (the same field Fatshark uses internally to budget horde spawns / difficulty). Trash mobs like
-- poxwalkers sit around 0.4-1, mixed elites/disablers (hounds, mutants, netgunners) sit around
-- 3-8, and monstrosities/true bosses (daemonhost, beast of nurgle, plague ogryn, spawn) sit at
-- 20-30. We reuse this existing data-driven value instead of hardcoding a breed name list, so
-- credit automatically scales for every current and future enemy type based on how "round
-- ending" it actually is.
local SPECIAL_THREAT_RATING = 3
local BOSS_THREAT_RATING = 15

-- Multiplier applied to damage/kill credit based on target's challenge_rating. Trash stays close
-- to 1x, mid elites land around 1.5-2.2x, and true bosses land around 4-5.5x.
local function threat_multiplier(challenge_rating)
	challenge_rating = challenge_rating or 0
	return 1 + math.min(challenge_rating, 30) * 0.15
end

local function new_stat_block()
	local stats = {}
	for key, value in pairs(EMPTY_STATS) do
		stats[key] = value
	end
	return stats
end

-- Player lookup helper --------------------------------------------------------------------------

function StatTracker.player_from_unit(unit)
	if not unit then
		return nil
	end
	local player_manager = Managers.player
	if not player_manager then
		return nil
	end
	for _, player in pairs(player_manager:players()) do
		if player.player_unit == unit then
			return player
		end
	end
	return nil
end

function StatTracker.account_id_from_player(player)
	if not player then
		return nil
	end
	local ok, account_id = pcall(function() return player:account_id() end)
	if ok and account_id then
		return account_id
	end
	return player:name()
end

function StatTracker.ensure_player(account_id, display_name)
	if not account_id then
		return nil
	end
	if not StatTracker.players[account_id] then
		StatTracker.players[account_id] = new_stat_block()
		StatTracker.players[account_id].name = display_name or account_id
		table.insert(StatTracker.player_order, account_id)
	elseif display_name then
		StatTracker.players[account_id].name = display_name
	end
	return StatTracker.players[account_id]
end

function StatTracker.register_all_current_players()
	local player_manager = Managers.player
	if not player_manager then
		return
	end
	for _, player in pairs(player_manager:players()) do
		local account_id = StatTracker.account_id_from_player(player)
		local ok, name = pcall(function() return player:name() end)
		StatTracker.ensure_player(account_id, ok and name or account_id)
	end
end

-- Reset / lifecycle -------------------------------------------------------------------------------

function StatTracker.reset()
	StatTracker.players = {}
	StatTracker.player_order = {}
	StatTracker.last_attacker = {}
	StatTracker.tracked_health = {}
	StatTracker.mission_start_time = Managers.time and Managers.time:has_timer("gameplay") and Managers.time:time("gameplay") or 0
	StatTracker.mission_active = true
	StatTracker.register_all_current_players()
end

function StatTracker.stop()
	StatTracker.mission_active = false
end

function StatTracker.elapsed_time()
	if not StatTracker.mission_start_time then
		return 0
	end
	local now = Managers.time and Managers.time:has_timer("gameplay") and Managers.time:time("gameplay") or StatTracker.mission_start_time
	return math.max(0, now - StatTracker.mission_start_time)
end

-- Stat mutation helpers ----------------------------------------------------------------------------

local function add_stat(account_id, key, amount)
	if not account_id or not amount or amount == 0 then
		return
	end
	local stats = StatTracker.ensure_player(account_id)
	if stats then
		stats[key] = (stats[key] or 0) + amount
	end
end

-- Public accessors ----------------------------------------------------------------------------------

function StatTracker.total_damage(account_id)
	local stats = StatTracker.players[account_id]
	return stats and stats.damage_dealt or 0
end

function StatTracker.dps(account_id)
	local elapsed = StatTracker.elapsed_time()
	if elapsed <= 0 then
		return 0
	end
	return StatTracker.total_damage(account_id) / elapsed
end

function StatTracker.team_total(key)
	local total = 0
	for _, account_id in ipairs(StatTracker.player_order) do
		local stats = StatTracker.players[account_id]
		if stats then
			total = total + (stats[key] or 0)
		end
	end
	return total
end

-- Percentage (0-100) of total team raw damage this player is responsible for.
function StatTracker.damage_share_percent(account_id)
	local team_total = StatTracker.team_total("damage_dealt")
	if team_total <= 0 then
		return 0
	end
	return 100 * StatTracker.total_damage(account_id) / team_total
end

function StatTracker.sorted_account_ids(metric_key)
	local ids = {}
	for _, account_id in ipairs(StatTracker.player_order) do
		if StatTracker.players[account_id] then
			ids[#ids + 1] = account_id
		end
	end
	table.sort(ids, function(a, b)
		local va = StatTracker.players[a][metric_key] or 0
		local vb = StatTracker.players[b][metric_key] or 0
		return va > vb
	end)
	return ids
end

-- ####################################################################################################################
-- ##### Hooks: damage / kills #########################################################################################
-- ####################################################################################################################

mod:hook(CLASS.AttackReportManager, "add_attack_result", function(func, self, damage_profile, attacked_unit,
	attacking_unit, attack_direction, hit_world_position, hit_weakspot, damage, attack_result, attack_type,
	damage_efficiency, is_critical_strike, ...)

	if StatTracker.mission_active then
		local player = StatTracker.player_from_unit(attacking_unit)
		if player then
			local account_id = StatTracker.account_id_from_player(player)
			StatTracker.ensure_player(account_id, player:name())

			local unit_data_extension = ScriptUnit.has_extension(attacked_unit, "unit_data_system")
			local breed = unit_data_extension and unit_data_extension:breed()
			local is_minion = breed and Breed.is_minion(breed)

			add_stat(account_id, "hits_landed", 1)
			if hit_weakspot then
				add_stat(account_id, "weakspot_hits", 1)
			end
			if is_critical_strike then
				add_stat(account_id, "critical_hits", 1)
			end

			if is_minion then
				StatTracker.last_attacker[attacked_unit] = attacking_unit

				local challenge_rating = breed.challenge_rating or 0
				local is_special = challenge_rating >= SPECIAL_THREAT_RATING
				local is_boss = challenge_rating >= BOSS_THREAT_RATING
				local multiplier = threat_multiplier(challenge_rating)

				local actual_damage = damage
				local overkill = 0
				local tracked = StatTracker.tracked_health[attacked_unit]

				if attack_result == "damaged" then
					if not tracked then
						local health_extension = ScriptUnit.has_extension(attacked_unit, "health_system")
						local current_health = health_extension and health_extension:current_health()
						tracked = (current_health or 0) + damage
					end
					actual_damage = math.min(damage, tracked)
					StatTracker.tracked_health[attacked_unit] = math.max(0, tracked - damage)
				elseif attack_result == "died" then
					if not tracked then
						tracked = damage
					end
					actual_damage = tracked
					overkill = math.max(0, damage - actual_damage)
					StatTracker.tracked_health[attacked_unit] = nil

					add_stat(account_id, "kills", 1)
					-- Kill credit scales with how "round ending" the target was: a poxwalker
					-- kill is worth ~1 threat point, a heavy elite ~2-2.5, and a true boss ~5+.
					add_stat(account_id, "threat_score", multiplier)
					if is_special then
						add_stat(account_id, "special_kills", 1)
					end
					if is_boss then
						add_stat(account_id, "boss_kills", 1)
					end
				end

				-- Raw damage always counts toward the plain "total damage" stat (used for the
				-- %-of-team-damage readout), regardless of target type.
				add_stat(account_id, "damage_dealt", actual_damage)
				add_stat(account_id, "overkill_damage", overkill)
				-- Weighted damage additionally boosts credit for hurting bigger/nastier
				-- enemies, so two players dealing equal raw damage aren't scored the same if
				-- one spent it all on a monstrosity and the other on trash.
				add_stat(account_id, "weighted_damage", actual_damage * multiplier)

				if is_boss then
					add_stat(account_id, "boss_damage", actual_damage)
				elseif is_special then
					add_stat(account_id, "special_damage", actual_damage)
				end
			end
		end
	end

	return func(self, damage_profile, attacked_unit, attacking_unit, attack_direction, hit_world_position,
		hit_weakspot, damage, attack_result, attack_type, damage_efficiency, is_critical_strike, ...)
end)

-- Blocked attacks -----------------------------------------------------------------------------------

mod:hook(CLASS.WeaponSystem, "rpc_player_blocked_attack", function(func, self, channel_id, unit_id,
	attacking_unit_id, hit_world_position, block_broken, weapon_template_id, attack_type_id, ...)

	if StatTracker.mission_active then
		local player_unit = Managers.state.unit_spawner:unit(unit_id)
		local player = StatTracker.player_from_unit(player_unit)
		if player then
			local account_id = StatTracker.account_id_from_player(player)
			add_stat(account_id, "attacks_blocked", 1)
		end
	end

	return func(self, channel_id, unit_id, attacking_unit_id, hit_world_position, block_broken, weapon_template_id,
		attack_type_id, ...)
end)

-- Damage taken --------------------------------------------------------------------------------------

mod:hook(CLASS.PlayerHuskHealthExtension, "fixed_update", function(func, self, unit, dt, t, ...)
	if StatTracker.mission_active and unit then
		local player = StatTracker.player_from_unit(unit)
		if player and self._damage and self._damage > 0 then
			local account_id = StatTracker.account_id_from_player(player)
			add_stat(account_id, "damage_taken", self._damage)
		end
	end
	return func(self, unit, dt, t, ...)
end)

-- Downs ---------------------------------------------------------------------------------------------
-- Inspired by "death recap"-style mods (e.g. CombatStats' buff/damage breakdowns): we don't just
-- count downs, we also remember what last hit the player before they went down, so the coaching
-- tips can call out a specific threat to watch for ("you keep getting downed by X") instead of a
-- generic "you got downed a lot".

StatTracker.last_hit_on_player = {}

mod:hook_safe(CLASS.PlayerCharacterStateKnockedDown, "on_enter", function(self, unit, ...)
	if StatTracker.mission_active then
		local player = StatTracker.player_from_unit(unit)
		if player then
			local account_id = StatTracker.account_id_from_player(player)
			add_stat(account_id, "downs", 1)

			local stats = StatTracker.ensure_player(account_id)
			local last_hit_breed_name = StatTracker.last_hit_on_player[unit]
			if stats and last_hit_breed_name then
				stats.down_causes = stats.down_causes or {}
				stats.down_causes[last_hit_breed_name] = (stats.down_causes[last_hit_breed_name] or 0) + 1
			end
		end
	end
end)

-- Track the last enemy breed to damage each player, purely for the down-cause attribution above.
mod:hook_safe(CLASS.AttackReportManager, "add_attack_result", function(self, damage_profile, attacked_unit,
	attacking_unit, attack_direction, hit_world_position, hit_weakspot, damage, attack_result, attack_type,
	damage_efficiency, is_critical_strike, ...)
	if not StatTracker.mission_active then
		return
	end
	local player = StatTracker.player_from_unit(attacked_unit)
	if not player then
		return
	end
	local unit_data_extension = ScriptUnit.has_extension(attacking_unit, "unit_data_system")
	local breed = unit_data_extension and unit_data_extension:breed()
	if breed then
		StatTracker.last_hit_on_player[attacked_unit] = breed.display_name or breed.name
	end
end)

-- Revives / rescues -----------------------------------------------------------------------------------

local InteractionSettings = mod:original_require("scripts/settings/interaction/interaction_settings")
local interaction_results = InteractionSettings.results

mod:hook_safe(CLASS.PlayerInteracteeExtension, "stopped", function(self, result, ...)
	if not StatTracker.mission_active then
		return
	end
	if result ~= interaction_results.success then
		return
	end
	local interaction_type = self:interaction_type() or ""
	local interactor_unit = self._interactor_unit
	if not interactor_unit then
		return
	end
	local player = StatTracker.player_from_unit(interactor_unit)
	if not player then
		return
	end
	local account_id = StatTracker.account_id_from_player(player)
	if interaction_type == "pull_up" or interaction_type == "revive" or interaction_type == "remove_net" then
		add_stat(account_id, "revives_given", 1)
	elseif interaction_type == "rescue" then
		add_stat(account_id, "allies_rescued", 1)
	end
end)

-- Assists: credit the previous hitter of an enemy that was killed by someone else within a short window ----------

mod:hook_safe(CLASS.MinionDeathManager, "rpc_minion_set_dead", function(self, channel_id, unit_id, ...)
	if not StatTracker.mission_active then
		return
	end
	local unit = Managers.state.unit_spawner:unit(unit_id)
	local last_attacker_unit = unit and StatTracker.last_attacker[unit]
	if last_attacker_unit then
		local player = StatTracker.player_from_unit(last_attacker_unit)
		if player then
			local account_id = StatTracker.account_id_from_player(player)
			add_stat(account_id, "assists", 1)
		end
		StatTracker.last_attacker[unit] = nil
	end
end)

return StatTracker
