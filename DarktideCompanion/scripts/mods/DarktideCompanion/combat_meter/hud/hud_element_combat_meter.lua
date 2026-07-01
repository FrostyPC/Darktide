local mod = get_mod("DarktideCompanion")

local Definitions = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/hud/hud_element_combat_meter_definitions")
local CombatMeterHudSettings = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/hud/hud_element_combat_meter_settings")
local UIWidget = mod:original_require("scripts/managers/ui/ui_widget")
local Color = Color

local StatTracker -- lazily fetched, set from combat_meter.lua via mod.stat_tracker

-- Sort order for the live overlay: total damage, DPS, or total kills.
local METRIC_DAMAGE = 1
local METRIC_DPS = 2
local METRIC_KILLS = 3

local HudElementCombatMeter = class("HudElementCombatMeter", "HudElementBase")

HudElementCombatMeter.init = function(self, parent, draw_layer, start_scale)
	HudElementCombatMeter.super.init(self, parent, draw_layer, start_scale, Definitions)
	self._background_widget = self:_create_widget("combat_meter_background", Definitions.widget_definitions.combat_meter_background)
	self._header_widget = self:_create_widget("header_row", Definitions.widget_definitions.header_row)
	self._row_widgets = {}
	for i = 1, Definitions.max_rows do
		local row = Definitions.row_definitions[i]
		self._row_widgets[i] = self:_create_widget(row.name_id, Definitions.widget_definitions[row.name_id])
	end
	self._refresh_timer = 0
	self._alpha_multiplier = 1
end

HudElementCombatMeter.destroy = function(self)
	HudElementCombatMeter.super.destroy(self)
end

local function sort_key()
	local metric_setting = mod:get("combat_meter_overlay_metric") or METRIC_DAMAGE
	if metric_setting == METRIC_DPS then
		return "dps"
	elseif metric_setting == METRIC_KILLS then
		return "kills"
	end
	return "damage_dealt"
end

local function sort_value(stat_tracker, account_id, key)
	if key == "dps" then
		return stat_tracker.dps(account_id)
	end
	local stats = stat_tracker.players[account_id]
	return stats and stats[key] or 0
end

-- The damage bar's fill color shifts from the neutral stat-bar green toward the "elite/boss"
-- highlight color as a larger share of a player's damage lands on high-threat targets. This
-- gives an at-a-glance signal for "this player is focusing the big/dangerous stuff" without
-- needing a dedicated column.
local BAR_COLOR_NORMAL = Color.terminal_stat_bar_foreground(255, true)
local BAR_COLOR_THREAT = Color.ui_hud_green_light(255, true)

local function lerp_color(a, b, t)
	return {
		a[1] + (b[1] - a[1]) * t,
		a[2] + (b[2] - a[2]) * t,
		a[3] + (b[3] - a[3]) * t,
		a[4] + (b[4] - a[4]) * t,
	}
end

HudElementCombatMeter.update = function(self, dt, t, ui_renderer, render_settings, input_service)
	HudElementCombatMeter.super.update(self, dt, t, ui_renderer, render_settings, input_service)

	local visible = mod:get("combat_meter_show_overlay") and mod.hud_visible ~= false
	self._alpha_multiplier = visible and 1 or 0

	if not visible then
		return
	end

	self._refresh_timer = self._refresh_timer - dt
	if self._refresh_timer > 0 then
		return
	end
	self._refresh_timer = 0.2

	StatTracker = mod.stat_tracker
	if not StatTracker then
		return
	end

	local key = sort_key()
	local ids = StatTracker.sorted_account_ids(key == "dps" and "damage_dealt" or key)

	local max_damage = 1
	for _, account_id in ipairs(ids) do
		local dmg = StatTracker.total_damage(account_id)
		if dmg > max_damage then
			max_damage = dmg
		end
	end

	self._background_widget.content.header_text = "COMBAT METER"

	for i = 1, Definitions.max_rows do
		local widget = self._row_widgets[i]
		local account_id = ids[i]

		if account_id then
			local stats = StatTracker.players[account_id]
			local damage = stats.damage_dealt or 0
			local fraction = math.min(1, damage / max_damage)
			local share_percent = StatTracker.damage_share_percent(account_id)

			widget.content.name_text = string.format("%d. %s", i, stats.name or "?")
			widget.content.damage_text = damage >= 1000 and string.format("%.1fk", damage / 1000) or string.format("%.0f", damage)
			widget.content.kills_text = tostring(stats.kills or 0)
			widget.content.share_text = string.format("%.0f%%", share_percent)

			local bar_max_width = CombatMeterHudSettings.bar_max_width
			local bar_height = widget.style.bar_bg.size[2]
			widget.style.bar_fill.size[1] = bar_max_width * fraction
			widget.style.bar_fill.size[2] = bar_height
			widget.style.bar_bg.size[1] = bar_max_width

			-- Threat ratio: what fraction of this player's damage landed on specials/elites/bosses.
			local threat_damage = (stats.special_damage or 0) + (stats.boss_damage or 0)
			local threat_ratio = damage > 0 and math.min(1, threat_damage / damage) or 0
			widget.style.bar_fill.color = lerp_color(BAR_COLOR_NORMAL, BAR_COLOR_THREAT, threat_ratio)

			widget.visible = true
		else
			widget.visible = false
		end
	end
end

HudElementCombatMeter._draw_widgets = function(self, dt, t, input_service, ui_renderer, render_settings)
	if self._alpha_multiplier == 0 then
		return
	end
	local previous_alpha = render_settings.alpha_multiplier
	render_settings.alpha_multiplier = self._alpha_multiplier

	UIWidget.draw(self._background_widget, ui_renderer)
	UIWidget.draw(self._header_widget, ui_renderer)
	for i = 1, Definitions.max_rows do
		local widget = self._row_widgets[i]
		if widget.visible then
			UIWidget.draw(widget, ui_renderer)
		end
	end

	render_settings.alpha_multiplier = previous_alpha
end

return HudElementCombatMeter
