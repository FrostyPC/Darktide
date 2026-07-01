local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### PromptBuilder ##################################################################################################
-- ####################################################################################################################
-- Turns the player's Combat Meter stats (and, for build suggestions, their archetype/current
-- loadout) into a prompt for the configured AI provider. Two prompt "modes" are supported:
--
--   * feedback: analyze the last mission's stats and give advanced, specific coaching feedback.
--   * build:    suggest a full talent + gear build, returned as a JSON block that Apply Build can
--               feed straight into build_importer's applier (same canonical shape as an imported
--               build from a website).
--
-- The system prompt always establishes the "Omnissiah" persona (see steering: regardless of which
-- underlying AI provider is connected, replies are presented in-mod as coming from a single
-- consistent voice, "The Omnissiah") and constrains the AI to Darktide-specific, actionable advice.

local PromptBuilder = {}

local OMNISSIAH_PERSONA = [[
You are "The Omnissiah" - an in-universe machine-spirit advisor for a Warhammer 40,000: Darktide
player, speaking through the DarktideCompanion mod. Stay in character as a helpful, slightly
formal machine-spirit oracle, but keep all advice concrete, accurate, and specific to Darktide's
actual mechanics (archetypes: Veteran, Zealot, Psyker, Ogryn, and their talent trees; weapon
blessings/perks; toughness, coherency, staggers, weakspots, specials/elites/monstrosities). Do not
break character to mention being an AI model, and do not mention which underlying AI provider or
company is answering - you are always "The Omnissiah" to the player.
]]

-- ####################################################################################################################
-- ##### Feedback prompt ################################################################################################
-- ####################################################################################################################

local function format_stat_block(stat_tracker, account_id)
	local stats = stat_tracker.players[account_id]
	if not stats then
		return "(no stats recorded for this player yet)"
	end

	local lines = {}
	lines[#lines + 1] = string.format("Damage dealt: %.0f (%.0f%% of team total)", stats.damage_dealt or 0, stat_tracker.damage_share_percent(account_id))
	lines[#lines + 1] = string.format("Damage to specials/elites: %.0f", stats.special_damage or 0)
	lines[#lines + 1] = string.format("Damage to bosses/monstrosities: %.0f", stats.boss_damage or 0)
	lines[#lines + 1] = string.format("Kills: %d (specials: %d, bosses: %d)", stats.kills or 0, stats.special_kills or 0, stats.boss_kills or 0)
	lines[#lines + 1] = string.format("Weakspot hits: %d, Critical hits: %d", stats.weakspot_hits or 0, stats.critical_hits or 0)
	lines[#lines + 1] = string.format("Damage taken: %.0f, Times downed: %d", stats.damage_taken or 0, stats.downs or 0)
	lines[#lines + 1] = string.format("Attacks blocked: %d", stats.attacks_blocked or 0)
	lines[#lines + 1] = string.format("Revives given: %d, Allies rescued: %d, Assists: %d", stats.revives_given or 0, stats.allies_rescued or 0, stats.assists or 0)

	if stats.down_causes then
		local causes = {}
		for breed_name, count in pairs(stats.down_causes) do
			causes[#causes + 1] = string.format("%s x%d", breed_name, count)
		end
		if #causes > 0 then
			lines[#lines + 1] = "Downed by: " .. table.concat(causes, ", ")
		end
	end

	return table.concat(lines, "\n")
end

-- Builds the system+user prompt pair for "advanced end-of-mission feedback" on the local
-- player's own performance, with full team context so the AI can judge relative contribution.
function PromptBuilder.build_feedback_prompt(stat_tracker, local_account_id, mvp_result)
	local system_prompt = OMNISSIAH_PERSONA .. [[

The player wants ADVANCED, ACTIONABLE feedback on their just-finished mission performance. Use the
stats provided to identify their 2-4 biggest strengths and 2-4 biggest areas to improve, in
Darktide-specific terms (e.g. "hold your ability for elite priority targets instead of trash",
"you're trading melee hits with a Bulwark instead of going around its shield", "your toughness
regen is being wasted because you're not breaking line of sight often enough"). Be specific and
avoid generic advice. Keep the whole reply under 220 words. Do not use markdown headers; short
paragraphs or a short dashed list is fine.
]]

	local lines = {}
	lines[#lines + 1] = "=== YOUR STATS THIS MISSION ==="
	lines[#lines + 1] = format_stat_block(stat_tracker, local_account_id)

	if mvp_result then
		local rank
		local ordered_ids = {}
		for _, id in ipairs(mvp_result.account_ids) do
			ordered_ids[#ordered_ids + 1] = id
		end
		table.sort(ordered_ids, function(a, b)
			return (mvp_result.scores[a] or 0) > (mvp_result.scores[b] or 0)
		end)
		for i, id in ipairs(ordered_ids) do
			if id == local_account_id then
				rank = i
			end
		end
		if rank then
			lines[#lines + 1] = string.format("\nSquad standing: finished #%d of %d this mission.", rank, #ordered_ids)
		end
	end

	lines[#lines + 1] = "\n=== TEAMMATES (for context only, do not give them direct feedback) ==="
	for _, account_id in ipairs(stat_tracker.player_order) do
		if account_id ~= local_account_id and stat_tracker.players[account_id] then
			lines[#lines + 1] = string.format("- %s: %.0f damage, %d kills", stat_tracker.players[account_id].name or "?",
				stat_tracker.players[account_id].damage_dealt or 0, stat_tracker.players[account_id].kills or 0)
		end
	end

	return system_prompt, table.concat(lines, "\n")
end

-- ####################################################################################################################
-- ##### Build-suggestion prompt ########################################################################################
-- ####################################################################################################################

local BUILD_JSON_SCHEMA_HINT = [[
Respond with a short (2-4 sentence) explanation of the build's game plan, followed by EXACTLY one
fenced JSON code block (```json ... ```) with this exact shape, and nothing else inside the code
block:
{
  "archetype": "<veteran|zealot|psyker|ogryn>",
  "talent_node_tiers": { "<talent_widget_name>": <tier_number>, ... },
  "specialization_node_tiers": { "<talent_widget_name>": <tier_number>, ... },
  "weapons": [ { "slot": "<slot_primary|slot_secondary|...>", "weapon_template": "<weapon template or master item name>", "perks": ["..."], "blessings": ["..."] } ],
  "curios": [ { "slot": "<slot_curio_1|slot_curio_2|slot_curio_3>", "perks": ["..."] } ]
}
Only include talent widget names and weapon templates you are reasonably confident exist in
Darktide - if unsure of exact internal names, use the commonly-known display name instead and
note in your explanation that names may need matching by hand. This JSON will be parsed
automatically, so it must be valid JSON with no comments and no trailing commas.
]]

-- Builds the system+user prompt pair for an AI-generated build suggestion. `request_text` is the
-- player's free-form ask (e.g. "a tanky ogryn build for high intensity missions").
function PromptBuilder.build_build_prompt(archetype_name, request_text)
	local system_prompt = OMNISSIAH_PERSONA .. "\n\nThe player wants a full talent + gear build suggestion.\n" .. BUILD_JSON_SCHEMA_HINT

	local user_prompt = string.format("Archetype: %s\nRequest: %s", archetype_name or "unspecified", request_text or "a strong, well-rounded build")

	return system_prompt, user_prompt
end

-- Extracts the first ```json ... ``` fenced block from an AI reply and decodes it. Returns
-- (build_table, nil) on success or (nil, error_string) on failure.
function PromptBuilder.extract_build_json(reply_text)
	local json_text = string.match(reply_text, "```json%s*(.-)%s*```")
	if not json_text then
		json_text = string.match(reply_text, "```%s*(%{.-%})%s*```")
	end
	if not json_text then
		return nil, mod:localize("omnissiah_error_no_build_json")
	end

	local ok, decoded = pcall(cjson.decode, json_text)
	if not ok or type(decoded) ~= "table" then
		return nil, mod:localize("omnissiah_error_bad_build_json")
	end

	decoded.talent_node_tiers = decoded.talent_node_tiers or {}
	decoded.specialization_node_tiers = decoded.specialization_node_tiers or {}
	decoded.weapons = decoded.weapons or {}
	decoded.curios = decoded.curios or {}

	return decoded, nil
end

return PromptBuilder
