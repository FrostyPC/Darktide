local mod = get_mod("DarktideCompanion")

local MinigameAssist = { in_game = false, next_scan_t = 0 }

local function game_time()
	local time_manager = Managers.time
	if time_manager and time_manager.has_timer and time_manager:has_timer("gameplay") then
		return time_manager:time("gameplay")
	end
	return 0
end

local function active_minigame()
	local ui_manager = Managers.ui
	if not ui_manager or not ui_manager.view_active then
		return nil
	end

	local candidates = {
		"scanner_display_view",
		"minigame_decode_symbols_view",
		"minigame_decode_search_view",
		"minigame_frequency_view",
		"minigame_view",
	}

	for _, view_name in ipairs(candidates) do
		if ui_manager:view_active(view_name) then
			return view_name
		end
	end
	return nil
end

local function try_submit_solution(view_name)
	local ui_manager = Managers.ui
	local view = ui_manager and ui_manager._views and ui_manager._views[view_name]
	if not view then
		return false
	end

	local success = pcall(function()
		if view.solve then
			view:solve()
		elseif view.submit_solution then
			view:submit_solution()
		elseif view._submit_solution then
			view:_submit_solution()
		elseif view.complete then
			view:complete()
		end
	end)

	return success
end

function MinigameAssist.update(dt)
	if not MinigameAssist.in_game or not mod:get("field_assistance_minigame_enabled") then
		return
	end

	local t = game_time()
	if t < MinigameAssist.next_scan_t then
		return
	end
	MinigameAssist.next_scan_t = t + 0.15

	local view_name = active_minigame()
	if view_name then
		try_submit_solution(view_name)
	end
end

function MinigameAssist.on_game_state_changed(status, state_name)
	if state_name == "GameplayStateRun" then
		MinigameAssist.in_game = status == "enter"
	end
end

return MinigameAssist
