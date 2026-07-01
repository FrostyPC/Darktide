local mod = get_mod("DarktideCompanion")

local ViewElementInputLegend = mod:original_require("scripts/ui/view_elements/view_element_input_legend/view_element_input_legend")

local Definitions = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/omnissiah_link/views/omnissiah_view_definitions")

local OmnissiahView = class("OmnissiahView", "BaseView")

-- ####################################################################################################################
-- ##### Small local helpers ############################################################################################
-- ####################################################################################################################

local function set_status(self, text)
	self._panel_widget.content.status_text = text or ""
end

local function set_reply(self, text)
	self._reply_widget.content.reply_text = text or ""
end

-- ####################################################################################################################
-- ##### Lifecycle ######################################################################################################
-- ####################################################################################################################

OmnissiahView.init = function(self, settings, context)
	self._definitions = Definitions
	OmnissiahView.super.init(self, self._definitions, settings)
	self._pass_draw = true
	self._pass_input = true
	self._is_busy = false
	self._last_build = nil
end

OmnissiahView.on_enter = function(self)
	OmnissiahView.super.on_enter(self)

	self._panel_widget = self._widgets_by_name["panel"]
	self._reply_widget = self._widgets_by_name["reply"]
	self._request_input_widget = self._widgets_by_name["request_input"]
	self._feedback_button_widget = self._widgets_by_name["feedback_button"]
	self._build_button_widget = self._widgets_by_name["build_button"]
	self._apply_build_button_widget = self._widgets_by_name["apply_build_button"]
	self._close_button_widget = self._widgets_by_name["close_button"]
	self._setup_button_widget = self._widgets_by_name["setup_button"]

	self._setup_background_widget = self._widgets_by_name["setup_background"]
	self._setup_key_input_widget = self._widgets_by_name["setup_key_input"]
	self._setup_model_input_widget = self._widgets_by_name["setup_model_input"]
	self._setup_endpoint_input_widget = self._widgets_by_name["setup_endpoint_input"]
	self._setup_save_button_widget = self._widgets_by_name["setup_save_button"]
	self._setup_cancel_button_widget = self._widgets_by_name["setup_cancel_button"]

	self._panel_widget.content.subtitle_text = mod:localize("omnissiah_subtitle")
	self._request_input_widget.content.placeholder_text = mod:localize("omnissiah_request_placeholder")
	self._reply_widget.content.reply_text = mod:localize("omnissiah_greeting")

	self._feedback_button_widget.content.text = mod:localize("omnissiah_feedback_button")
	self._build_button_widget.content.text = mod:localize("omnissiah_build_button")
	self._apply_build_button_widget.content.text = mod:localize("omnissiah_apply_build_button")
	self._close_button_widget.content.text = mod:localize("importer_close_button")
	self._setup_button_widget.content.text = mod:localize("omnissiah_setup_button")

	self._setup_background_widget.content.setup_title_text = mod:localize("omnissiah_setup_title")
	self._setup_background_widget.content.setup_instructions_text = mod:localize("omnissiah_setup_instructions")
	self._setup_background_widget.content.setup_key_label_text = mod:localize("omnissiah_setup_key_label")
	self._setup_key_input_widget.content.placeholder_text = mod:localize("omnissiah_setup_key_placeholder")
	self._setup_model_input_widget.content.placeholder_text = mod:localize("omnissiah_setup_model_placeholder")
	self._setup_endpoint_input_widget.content.placeholder_text = mod:localize("omnissiah_setup_endpoint_placeholder")
	self._setup_save_button_widget.content.text = mod:localize("omnissiah_setup_save_button")
	self._setup_cancel_button_widget.content.text = mod:localize("importer_close_button")

	-- Pre-fill the setup fields with whatever is already saved, so re-opening setup to switch
	-- providers or rotate a key doesn't require retyping everything from scratch.
	self._setup_key_input_widget.content.input_text = mod:get("omnissiah_api_key") or ""
	self._setup_model_input_widget.content.input_text = mod:get("omnissiah_model") or ""
	self._setup_endpoint_input_widget.content.input_text = mod:get("omnissiah_custom_endpoint") or ""

	self:_set_apply_button_visible(false)
	self:_set_setup_visible(not self:_has_api_key())

	self:_setup_input_legend()
end

OmnissiahView._setup_input_legend = function(self)
	self._input_legend_element = self:_add_element(ViewElementInputLegend, "input_legend", 10)
	local legend_inputs = self._definitions.legend_inputs
	for i = 1, #legend_inputs do
		local legend_input = legend_inputs[i]
		local on_pressed_callback = legend_input.on_pressed_callback and callback(self, legend_input.on_pressed_callback)
		self._input_legend_element:add_entry(legend_input.display_name, legend_input.input_action,
			legend_input.visibility_function, on_pressed_callback, legend_input.alignment)
	end
end

OmnissiahView.cb_on_close_pressed = function(self)
	Managers.ui:close_view("omnissiah_view")
end

OmnissiahView._set_apply_button_visible = function(self, visible)
	self._apply_build_button_widget.visible = visible
end

-- ####################################################################################################################
-- ##### Setup ("Rite of Connection") panel ############################################################################
-- ####################################################################################################################

OmnissiahView._has_api_key = function(self)
	local key = mod:get("omnissiah_api_key")
	return key ~= nil and key ~= ""
end

OmnissiahView._set_setup_visible = function(self, visible)
	self._setup_background_widget.visible = visible
	self._setup_key_input_widget.visible = visible
	self._setup_model_input_widget.visible = visible
	self._setup_endpoint_input_widget.visible = visible
	self._setup_save_button_widget.visible = visible
	self._setup_cancel_button_widget.visible = visible
end

OmnissiahView._save_setup = function(self)
	local api_key = self._setup_key_input_widget.content.input_text or ""
	local model = self._setup_model_input_widget.content.input_text or ""
	local endpoint = self._setup_endpoint_input_widget.content.input_text or ""

	mod:set("omnissiah_api_key", api_key, true)
	mod:set("omnissiah_model", model, true)
	mod:set("omnissiah_custom_endpoint", endpoint, true)

	self:_set_setup_visible(false)
	set_status(self, api_key ~= "" and mod:localize("omnissiah_setup_saved") or "")
end

-- ####################################################################################################################
-- ##### Feedback request ##############################################################################################
-- ####################################################################################################################

OmnissiahView._request_feedback = function(self)
	if self._is_busy then
		return
	end
	if not self:_has_api_key() then
		self:_set_setup_visible(true)
		return
	end

	local stat_tracker = mod.stat_tracker
	local MvpScoring = mod.mvp_scoring
	local AiClient = mod.omnissiah_link.ai_client
	local PromptBuilder = mod.omnissiah_link.prompt_builder

	if not stat_tracker or not next(stat_tracker.players) then
		set_reply(self, mod:localize("omnissiah_error_no_stats"))
		return
	end

	local local_player = Managers.player and Managers.player:local_player(1)
	local local_account_id = local_player and stat_tracker.account_id_from_player(local_player)
	if not local_account_id or not stat_tracker.players[local_account_id] then
		set_reply(self, mod:localize("omnissiah_error_no_stats"))
		return
	end

	local mvp_result = MvpScoring.compute(stat_tracker)
	local system_prompt, user_prompt = PromptBuilder.build_feedback_prompt(stat_tracker, local_account_id, mvp_result)

	self._is_busy = true
	set_status(self, mod:localize("omnissiah_status_thinking"))
	set_reply(self, "")
	self:_set_apply_button_visible(false)

	AiClient.ask(system_prompt, user_prompt):next(function(reply)
		self._is_busy = false
		set_status(self, "")
		set_reply(self, reply)
	end):catch(function(err)
		self._is_busy = false
		set_status(self, "")
		set_reply(self, tostring(err))
	end)
end

-- ####################################################################################################################
-- ##### Build suggestion request ######################################################################################
-- ####################################################################################################################

OmnissiahView._request_build = function(self)
	if self._is_busy then
		return
	end
	if not self:_has_api_key() then
		self:_set_setup_visible(true)
		return
	end

	local AiClient = mod.omnissiah_link.ai_client
	local PromptBuilder = mod.omnissiah_link.prompt_builder

	local local_player = Managers.player and Managers.player:local_player(1)
	local profile = local_player and local_player:profile()
	local archetype_name = profile and profile.archetype and profile.archetype.name

	local request_text = self._request_input_widget.content.input_text
	if not request_text or request_text == "" then
		request_text = nil
	end

	local system_prompt, user_prompt = PromptBuilder.build_build_prompt(archetype_name, request_text)

	self._is_busy = true
	set_status(self, mod:localize("omnissiah_status_thinking"))
	set_reply(self, "")
	self:_set_apply_button_visible(false)
	self._last_build = nil

	AiClient.ask(system_prompt, user_prompt):next(function(reply)
		self._is_busy = false
		set_status(self, "")
		set_reply(self, reply)

		local build, parse_error = PromptBuilder.extract_build_json(reply)
		if build then
			self._last_build = build
			self:_set_apply_button_visible(true)
		elseif parse_error then
			set_status(self, parse_error)
		end
	end):catch(function(err)
		self._is_busy = false
		set_status(self, "")
		set_reply(self, tostring(err))
	end)
end

-- ####################################################################################################################
-- ##### Apply suggested build #########################################################################################
-- ####################################################################################################################

OmnissiahView._apply_last_build = function(self)
	if self._is_busy or not self._last_build then
		return
	end

	local BuildApplier = mod.build_importer.applier

	local player_manager = Managers.player
	local local_player = player_manager and player_manager:local_player(1)
	if not local_player then
		set_status(self, mod:localize("error_no_player"))
		return
	end

	local profile = local_player:profile()
	local has_character_id_method = type(local_player.character_id) == "function"
	local character_id = has_character_id_method and local_player:character_id() or nil

	if not profile or not character_id then
		set_status(self, mod:localize("error_no_player"))
		return
	end

	self._is_busy = true
	set_status(self, mod:localize("importer_status_applying"))

	BuildApplier.apply(local_player, profile, character_id, self._last_build):next(function(report)
		self._is_busy = false
		local missing_count = #(report.missing or {})
		if missing_count > 0 then
			set_status(self, string.format("%s (%d %s)", mod:localize("importer_status_done_partial"), missing_count, mod:localize("importer_missing_gear_suffix")))
		else
			set_status(self, mod:localize("importer_status_done"))
		end
	end):catch(function(err)
		self._is_busy = false
		mod:error("(OmnissiahLink) apply build failed: %s", tostring(err))
		set_status(self, mod:localize("error_apply_failed"))
	end)
end

-- ####################################################################################################################
-- ##### Update / input #################################################################################################
-- ####################################################################################################################

OmnissiahView.update = function(self, dt, t, input_service)
	local pass_on_input, pass_on_draw = OmnissiahView.super.update(self, dt, t, input_service)

	local setup_hotspot = self._setup_button_widget.content.hotspot
	if setup_hotspot and setup_hotspot.on_pressed then
		self._setup_key_input_widget.content.input_text = mod:get("omnissiah_api_key") or ""
		self._setup_model_input_widget.content.input_text = mod:get("omnissiah_model") or ""
		self._setup_endpoint_input_widget.content.input_text = mod:get("omnissiah_custom_endpoint") or ""
		self:_set_setup_visible(true)
	end

	local setup_save_hotspot = self._setup_save_button_widget.content.hotspot
	if setup_save_hotspot and setup_save_hotspot.on_pressed then
		self:_save_setup()
	end

	local setup_cancel_hotspot = self._setup_cancel_button_widget.content.hotspot
	if setup_cancel_hotspot and setup_cancel_hotspot.on_pressed then
		self:_set_setup_visible(false)
	end

	local feedback_hotspot = self._feedback_button_widget.content.hotspot
	if feedback_hotspot and feedback_hotspot.on_pressed then
		self:_request_feedback()
	end

	local build_hotspot = self._build_button_widget.content.hotspot
	if build_hotspot and build_hotspot.on_pressed then
		self:_request_build()
	end

	local apply_hotspot = self._apply_build_button_widget.content.hotspot
	if apply_hotspot and apply_hotspot.on_pressed then
		self:_apply_last_build()
	end

	local close_hotspot = self._close_button_widget.content.hotspot
	if close_hotspot and close_hotspot.on_pressed then
		self:cb_on_close_pressed()
	end

	return pass_on_input, pass_on_draw
end

return OmnissiahView
