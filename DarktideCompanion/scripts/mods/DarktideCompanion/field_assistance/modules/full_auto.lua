local mod = get_mod("DarktideCompanion")

local FullAuto = { in_game = false, attack_cooldown = 0 }

local function local_player_unit()
	local player_manager = Managers.player
	local player = player_manager and player_manager.local_player and player_manager:local_player(1)
	return player and player.player_unit
end

local function input_pressed(action_name)
	local input_manager = Managers.input
	local service = input_manager and input_manager.get_input_service and input_manager:get_input_service("Ingame")
	if not service then
		return false
	end
	if service.get and service:get(action_name) then
		return true
	end
	if service._get and service:_get(action_name) then
		return true
	end
	return false
end

local function queue_primary_attack(unit)
	local extension_manager = Managers.state and Managers.state.extension
	local weapon_system = extension_manager and extension_manager.system and extension_manager:system("weapon_system")
	if not weapon_system then
		return false
	end

	local success = pcall(function()
		if weapon_system.queue_action then
			weapon_system:queue_action(unit, "action_one_pressed")
		elseif weapon_system._queue_action then
			weapon_system:_queue_action(unit, "action_one_pressed")
		end
	end)

	return success
end

function FullAuto.update(dt)
	if not FullAuto.in_game or not mod:get("field_assistance_full_auto_enabled") then
		return
	end

	FullAuto.attack_cooldown = math.max(0, FullAuto.attack_cooldown - dt)
	if FullAuto.attack_cooldown > 0 or not input_pressed("action_one_hold") then
		return
	end

	local unit = local_player_unit()
	if unit and queue_primary_attack(unit) then
		FullAuto.attack_cooldown = 0.08
	end
end

function FullAuto.on_game_state_changed(status, state_name)
	if state_name == "GameplayStateRun" then
		FullAuto.in_game = status == "enter"
	end
end

return FullAuto
