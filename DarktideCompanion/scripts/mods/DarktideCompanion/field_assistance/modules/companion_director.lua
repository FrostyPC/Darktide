local mod = get_mod("DarktideCompanion")

local CompanionDirector = { in_game = false, next_scan_t = 0 }

local function game_time()
	local time_manager = Managers.time
	if time_manager and time_manager.has_timer and time_manager:has_timer("gameplay") then
		return time_manager:time("gameplay")
	end
	return 0
end

local function local_player()
	local player_manager = Managers.player
	return player_manager and player_manager.local_player and player_manager:local_player(1)
end

local function current_marked_unit()
	local player = local_player()
	local unit = player and player.player_unit
	local extension_manager = Managers.state and Managers.state.extension
	if not unit or not extension_manager or not extension_manager.read_component then
		return nil
	end

	local success, smart_tag_component = pcall(function()
		return extension_manager:read_component(unit, "smart_tag")
	end)
	if success and smart_tag_component and smart_tag_component.target_unit then
		return smart_tag_component.target_unit
	end
	return nil
end

local function request_bot_order(order_name, target_unit)
	local bot_manager = Managers.state and Managers.state.bot
	if not bot_manager then
		return false
	end

	local success = pcall(function()
		if bot_manager.request_order then
			bot_manager:request_order(order_name, target_unit)
		elseif bot_manager.set_priority_order then
			bot_manager:set_priority_order(order_name, target_unit)
		end
	end)

	return success
end

function CompanionDirector.command_servo_hack()
	if not mod:get("field_assistance_companion_enabled") or not mod:get("field_assistance_companion_servo_hack") then
		mod:notify("Darktide Companion: servo-skull hacking assist is disabled.")
		return
	end

	if request_bot_order("servo_skull_hack", current_marked_unit()) then
		mod:notify("Darktide Companion: servo-skull hack command sent.")
	else
		mod:notify("Darktide Companion: no local servo-skull command endpoint was available.")
	end
end

function CompanionDirector.update(dt)
	if not CompanionDirector.in_game or not mod:get("field_assistance_companion_enabled") then
		return
	end

	local t = game_time()
	if t < CompanionDirector.next_scan_t then
		return
	end
	CompanionDirector.next_scan_t = t + 0.5

	if mod:get("field_assistance_companion_revives") then
		request_bot_order("revive_downed_player")
	end
	if mod:get("field_assistance_companion_medicae") then
		request_bot_order("use_medicae_station")
	end
	if mod:get("field_assistance_companion_targeting") then
		request_bot_order("focus_marked_target", current_marked_unit())
	end
end

function CompanionDirector.on_game_state_changed(status, state_name)
	if state_name == "GameplayStateRun" then
		CompanionDirector.in_game = status == "enter"
	end
end

return CompanionDirector
