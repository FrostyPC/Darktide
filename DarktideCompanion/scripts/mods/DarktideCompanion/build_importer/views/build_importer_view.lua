local mod = get_mod("DarktideCompanion")

local ViewElementInputLegend = mod:original_require("scripts/ui/view_elements/view_element_input_legend/view_element_input_legend")

local Definitions = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/build_importer/views/build_importer_view_definitions")

local BuildImporterView = class("BuildImporterView", "BaseView")

BuildImporterView.init = function(self, settings, context)
	self._definitions = Definitions
	BuildImporterView.super.init(self, self._definitions, settings)
	self._pass_draw = true
	self._pass_input = true
	self._is_importing = false
end

BuildImporterView.on_enter = function(self)
	BuildImporterView.super.on_enter(self)

	self._panel_widget = self._widgets_by_name["panel"]
	self._url_input_widget = self._widgets_by_name["url_input"]
	self._import_button_widget = self._widgets_by_name["import_button"]
	self._close_button_widget = self._widgets_by_name["close_button"]

	self._panel_widget.content.instructions_text = mod:localize("importer_instructions")
	self._panel_widget.content.status_text = ""

	self._import_button_widget.content.text = mod:localize("importer_import_button")
	self._close_button_widget.content.text = mod:localize("importer_close_button")

	self:_setup_input_legend()
end

BuildImporterView._setup_input_legend = function(self)
	self._input_legend_element = self:_add_element(ViewElementInputLegend, "input_legend", 10)
	local legend_inputs = self._definitions.legend_inputs
	for i = 1, #legend_inputs do
		local legend_input = legend_inputs[i]
		local on_pressed_callback = legend_input.on_pressed_callback and callback(self, legend_input.on_pressed_callback)
		self._input_legend_element:add_entry(legend_input.display_name, legend_input.input_action,
			legend_input.visibility_function, on_pressed_callback, legend_input.alignment)
	end
end

BuildImporterView.cb_on_close_pressed = function(self)
	Managers.ui:close_view("build_importer_view")
end

local function set_status(self, text, is_error)
	self._panel_widget.content.status_text = text or ""
end

BuildImporterView._start_import = function(self)
	if self._is_importing then
		return
	end

	local url = self._url_input_widget.content.input_text
	if not url or url == "" then
		set_status(self, mod:localize("error_no_url"), true)
		return
	end

	self._is_importing = true
	set_status(self, mod:localize("importer_status_fetching"))

	local BuildFetcher = mod.build_importer.fetcher
	local BuildParser = mod.build_importer.parser
	local BuildApplier = mod.build_importer.applier

	local provider = BuildFetcher.detect_provider(url)

	BuildFetcher.fetch(url):next(function(data)
		set_status(self, mod:localize("importer_status_parsing"))

		local build, parse_error = BuildParser.parse(provider and provider.id, data)
		if not build then
			set_status(self, parse_error or mod:localize("error_parse_failed"), true)
			self._is_importing = false
			return
		end

		set_status(self, mod:localize("importer_status_applying"))

		local player_manager = Managers.player
		local local_player = player_manager and player_manager:local_player(1)
		if not local_player then
			set_status(self, mod:localize("error_no_player"), true)
			self._is_importing = false
			return
		end

		local profile = local_player:profile()
		local has_character_id_method = type(local_player.character_id) == "function"
		local character_id = has_character_id_method and local_player:character_id() or nil

		if not profile or not character_id then
			set_status(self, mod:localize("error_no_player"), true)
			self._is_importing = false
			return
		end

		BuildApplier.apply(local_player, profile, character_id, build):next(function(report)
			self._is_importing = false
			local equipped_count = #(report.equipped or {})
			local missing_count = #(report.missing or {})
			if missing_count > 0 then
				set_status(self, string.format("%s (%d %s)",
					mod:localize("importer_status_done_partial"), missing_count, mod:localize("importer_missing_gear_suffix")))
			else
				set_status(self, mod:localize("importer_status_done"))
			end
		end):catch(function(err)
			self._is_importing = false
			mod:error("(BuildImporter) apply failed: %s", tostring(err))
			set_status(self, mod:localize("error_apply_failed"), true)
		end)
	end):catch(function(err)
		self._is_importing = false
		set_status(self, tostring(err), true)
	end)
end

BuildImporterView.update = function(self, dt, t, input_service)
	local pass_on_input, pass_on_draw = BuildImporterView.super.update(self, dt, t, input_service)

	local import_hotspot = self._import_button_widget.content.hotspot
	if import_hotspot and import_hotspot.on_pressed then
		self:_start_import()
	end

	local close_hotspot = self._close_button_widget.content.hotspot
	if close_hotspot and close_hotspot.on_pressed then
		self:cb_on_close_pressed()
	end

	return pass_on_input, pass_on_draw
end

return BuildImporterView
