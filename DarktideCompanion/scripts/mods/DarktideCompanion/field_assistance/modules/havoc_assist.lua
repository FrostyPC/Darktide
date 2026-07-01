local mod = get_mod("DarktideCompanion")

local HavocAssist = { in_game = false, last_assignment = nil }

local function havoc_assignment()
	local data_service = Managers.data_service
	local havoc_service = data_service and (data_service.havoc or data_service.havoc_missions)
	if not havoc_service then
		return nil
	end

	local success, assignment = pcall(function()
		if havoc_service.current_assignment then
			return havoc_service:current_assignment()
		elseif havoc_service.get_current_assignment then
			return havoc_service:get_current_assignment()
		elseif havoc_service.assignment then
			return havoc_service:assignment()
		end
	end)
	return success and assignment or nil
end

local function assignment_summary(assignment)
	if not assignment then
		return "No Havoc assignment data is exposed to the local client right now."
	end

	local level = assignment.level or assignment.rank or assignment.havoc_rank or "?"
	local mission = assignment.mission_name or assignment.map or assignment.mission or "unknown mission"
	local modifiers = assignment.modifiers or assignment.conditions or {}
	local modifier_names = {}

	for _, modifier in ipairs(modifiers) do
		modifier_names[#modifier_names + 1] = type(modifier) == "table" and (modifier.display_name or modifier.name or modifier.id) or tostring(modifier)
	end

	return string.format("Havoc %s - %s - %s", tostring(level), tostring(mission), table.concat(modifier_names, ", "))
end

local function send_chat(message)
	local chat_manager = Managers.chat or (Managers.state and Managers.state.chat)
	if not chat_manager then
		mod:notify(message)
		return
	end

	local success = pcall(function()
		if chat_manager.send_channel_message then
			chat_manager:send_channel_message("party", message)
		elseif chat_manager.send_message then
			chat_manager:send_message("party", message)
		else
			mod:notify(message)
		end
	end)
	if not success then
		mod:notify(message)
	end
end

function HavocAssist.broadcast_current_assignment()
	if not mod:get("field_assistance_havoc_enabled") then
		mod:notify("Darktide Companion: Havoc/Raid assistance is disabled.")
		return
	end

	send_chat("[Darktide Companion] " .. assignment_summary(havoc_assignment()))
end

function HavocAssist.update(dt)
	if not HavocAssist.in_game or not mod:get("field_assistance_havoc_enabled") then
		return
	end
	HavocAssist.last_assignment = havoc_assignment()
end

function HavocAssist.on_game_state_changed(status, state_name)
	if state_name == "GameplayStateRun" then
		HavocAssist.in_game = status == "enter"
	end
end

return HavocAssist
