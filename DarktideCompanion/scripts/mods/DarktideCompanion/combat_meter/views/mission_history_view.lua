local mod = get_mod("DarktideCompanion")

local ViewElementInputLegend = mod:original_require("scripts/ui/view_elements/view_element_input_legend/view_element_input_legend")

local Definitions = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/combat_meter/views/mission_history_view_definitions")

local MissionHistoryView = class("MissionHistoryView", "BaseView")

MissionHistoryView.init = function(self, settings, context)
	self._definitions = Definitions
	MissionHistoryView.super.init(self, self._definitions, settings)
	self._pass_draw = true
	self._pass_input = true
end

MissionHistoryView.on_enter = function(self)
	MissionHistoryView.super.on_enter(self)

	self._panel_widget = self._widgets_by_name["panel"]
	self._close_button_widget = self._widgets_by_name["close_button"]
	self._clear_button_widget = self._widgets_by_name["clear_button"]
	self._row_widgets = {}
	for _, row in ipairs(Definitions.row_definitions) do
		self._row_widgets[#self._row_widgets + 1] = self._widgets_by_name[row.name_id]
	end

	self._panel_widget.content.title_text = mod:localize("history_view_title")
	self._close_button_widget.content.text = mod:localize("importer_close_button")
	self._clear_button_widget.content.text = mod:localize("history_clear_button")

	self:_setup_input_legend()
	self:_populate()
end

MissionHistoryView._setup_input_legend = function(self)
	self._input_legend_element = self:_add_element(ViewElementInputLegend, "input_legend", 10)
	local legend_inputs = self._definitions.legend_inputs
	for i = 1, #legend_inputs do
		local legend_input = legend_inputs[i]
		local on_pressed_callback = legend_input.on_pressed_callback and callback(self, legend_input.on_pressed_callback)
		self._input_legend_element:add_entry(legend_input.display_name, legend_input.input_action,
			legend_input.visibility_function, on_pressed_callback, legend_input.alignment)
	end
end

MissionHistoryView.cb_on_close_pressed = function(self)
	Managers.ui:close_view("mission_history_view")
end

local function format_entry_line(entry)
	local minutes = math.floor((entry.duration_seconds or 0) / 60)
	local seconds = (entry.duration_seconds or 0) % 60
	local date_string = os.date("%m/%d %H:%M", entry.timestamp)

	local player_parts = {}
	for _, player in ipairs(entry.players or {}) do
		local marker = player.is_mvp and "*" or ""
		player_parts[#player_parts + 1] = string.format("%s%s(%d dmg, %d kills)", marker, player.name, player.damage, player.kills)
	end

	return string.format("%s  [%dm%02ds]  %s", date_string, minutes, seconds, table.concat(player_parts, "  |  "))
end

MissionHistoryView._populate = function(self)
	local MissionHistory = mod.mission_history
	local history = MissionHistory and MissionHistory.get_all() or {}

	self._panel_widget.content.empty_text = #history == 0 and mod:localize("history_empty") or ""

	for i, widget in ipairs(self._row_widgets) do
		local entry = history[i]
		if entry then
			widget.content.row_text = format_entry_line(entry)
			widget.visible = true
		else
			widget.visible = false
		end
	end
end

MissionHistoryView.update = function(self, dt, t, input_service)
	local pass_on_input, pass_on_draw = MissionHistoryView.super.update(self, dt, t, input_service)

	local close_hotspot = self._close_button_widget.content.hotspot
	if close_hotspot and close_hotspot.on_pressed then
		self:cb_on_close_pressed()
	end

	local clear_hotspot = self._clear_button_widget.content.hotspot
	if clear_hotspot and clear_hotspot.on_pressed then
		mod.mission_history.clear()
		self:_populate()
	end

	return pass_on_input, pass_on_draw
end

return MissionHistoryView
