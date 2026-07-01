local mod = get_mod("DarktideCompanion")

local UIWidget = mod:original_require("scripts/managers/ui/ui_widget")
local ViewElementInputLegend = mod:original_require("scripts/ui/view_elements/view_element_input_legend/view_element_input_legend")
local Color = Color

local Definitions = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/combat_report_view_definitions")

local CombatReportView = class("CombatReportView", "BaseView")

CombatReportView.init = function(self, settings, context)
	self._definitions = Definitions
	CombatReportView.super.init(self, self._definitions, settings)
	self._pass_draw = true
	self._pass_input = true
end

CombatReportView.on_enter = function(self)
	CombatReportView.super.on_enter(self)

	self._panel_widget = self._widgets_by_name["panel"]
	self._header_widget = self._widgets_by_name["header_row"]
	self._tips_header_widget = self._widgets_by_name["tips_header"]
	self._tips_body_widget = self._widgets_by_name["tips_body"]
	self._row_widgets = {}
	for _, row in ipairs(Definitions.row_definitions) do
		self._row_widgets[#self._row_widgets + 1] = self._widgets_by_name[row.name_id]
	end
	self._history_button_widget = self._widgets_by_name["history_button"]
	self._history_button_widget.content.text = mod:localize("history_open_button")

	self:_setup_input_legend()
	self:_populate()
end

CombatReportView.update = function(self, dt, t, input_service)
	local pass_on_input, pass_on_draw = CombatReportView.super.update(self, dt, t, input_service)

	local history_hotspot = self._history_button_widget.content.hotspot
	if history_hotspot and history_hotspot.on_pressed then
		mod._features.combat_meter.open_history()
	end

	return pass_on_input, pass_on_draw
end

CombatReportView._setup_input_legend = function(self)
	self._input_legend_element = self:_add_element(ViewElementInputLegend, "input_legend", 10)
	local legend_inputs = self._definitions.legend_inputs
	for i = 1, #legend_inputs do
		local legend_input = legend_inputs[i]
		local on_pressed_callback = legend_input.on_pressed_callback and callback(self, legend_input.on_pressed_callback)
		self._input_legend_element:add_entry(legend_input.display_name, legend_input.input_action,
			legend_input.visibility_function, on_pressed_callback, legend_input.alignment)
	end
end

CombatReportView.cb_on_close_pressed = function(self)
	Managers.ui:close_view("combat_report_view")
end

local function format_number(value)
	value = value or 0
	if value >= 1000 then
		return string.format("%.1fk", value / 1000)
	end
	return string.format("%.0f", value)
end

CombatReportView._populate = function(self)
	local stat_tracker = mod.stat_tracker
	local MvpScoring = mod.mvp_scoring
	if not stat_tracker or not MvpScoring then
		return
	end

	local result = MvpScoring.compute(stat_tracker)
	self._panel_widget.content.title_text = mod:localize("report_title")

	local mvp_name = result.mvp_id and stat_tracker.players[result.mvp_id] and stat_tracker.players[result.mvp_id].name
	if mvp_name then
		self._panel_widget.content.mvp_banner_text = string.format("%s: %s", mod:localize("report_mvp"), mvp_name)
	else
		self._panel_widget.content.mvp_banner_text = ""
	end

	local Awards = mod.awards
	if Awards then
		local awards = Awards.compute(stat_tracker)
		local award_parts = {}
		for _, award in ipairs(awards) do
			award_parts[#award_parts + 1] = string.format("%s: %s", mod:localize(award.title_key), award.player_name)
		end
		self._panel_widget.content.awards_text = table.concat(award_parts, "   |   ")
	end

	-- Sort by score, descending.
	local ordered_ids = {}
	for _, account_id in ipairs(result.account_ids) do
		ordered_ids[#ordered_ids + 1] = account_id
	end
	table.sort(ordered_ids, function(a, b)
		return (result.scores[a] or 0) > (result.scores[b] or 0)
	end)

	for i, widget in ipairs(self._row_widgets) do
		local account_id = ordered_ids[i]
		if account_id then
			local stats = stat_tracker.players[account_id]
			widget.content.name_text = string.format("#%d  %s", i, stats.name or "?")
			widget.content.damage_text = format_number(stats.damage_dealt)
			widget.content.share_text = string.format("%.0f%%", stat_tracker.damage_share_percent(account_id))
			widget.content.kills_text = tostring(stats.kills or 0)
			widget.content.damage_taken_text = format_number(stats.damage_taken)
			widget.content.downs_text = tostring(stats.downs or 0)
			widget.content.revives_text = tostring(stats.revives_given or 0)
			widget.content.score_text = string.format("%.0f", result.scores[account_id] or 0)

			if account_id == result.mvp_id then
				widget.style.highlight.color = Color.ui_hud_green_light(40, true)
			elseif account_id == result.low_id then
				widget.style.highlight.color = Color.terminal_text_warning_dark(40, true)
			else
				widget.style.highlight.color = Color.terminal_background_selected(0, true)
			end
			widget.visible = true
		else
			widget.visible = false
		end
	end

	if mod:get("combat_meter_show_tips") then
		self._tips_header_widget.visible = true
		self._tips_body_widget.visible = true

		local local_player = Managers.player and Managers.player:local_player(1)
		local local_account_id = local_player and stat_tracker.account_id_from_player(local_player)
		local lines = {}
		if local_account_id and stat_tracker.players[local_account_id] then
			local tips = MvpScoring.generate_tips(stat_tracker, local_account_id, result)
			for _, tip in ipairs(tips) do
				if type(tip) == "table" then
					lines[#lines + 1] = "- " .. mod:localize(tip.key, unpack(tip.args))
				else
					lines[#lines + 1] = "- " .. mod:localize(tip)
				end
			end
		end
		self._tips_body_widget.content.tips_body_text = table.concat(lines, "\n\n")
	else
		self._tips_header_widget.visible = false
		self._tips_body_widget.visible = false
	end
end

return CombatReportView
