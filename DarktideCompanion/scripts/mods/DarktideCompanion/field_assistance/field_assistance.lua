local mod = get_mod("DarktideCompanion")

local FieldAssistance = {}

FieldAssistance.full_auto = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/field_assistance/modules/full_auto")
FieldAssistance.companion = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/field_assistance/modules/companion_director")
FieldAssistance.minigames = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/field_assistance/modules/minigame_assist")
FieldAssistance.havoc = mod:io_dofile("DarktideCompanion/scripts/mods/DarktideCompanion/field_assistance/modules/havoc_assist")

mod.field_assistance = FieldAssistance

function mod.field_assistance_keybind_toggle_full_auto()
	mod:set("field_assistance_full_auto_enabled", not mod:get("field_assistance_full_auto_enabled"), true)
	local state = mod:get("field_assistance_full_auto_enabled") and "enabled" or "disabled"
	mod:notify("Darktide Companion: full-auto assist " .. state .. ".")
end

function mod.field_assistance_keybind_servo_hack()
	FieldAssistance.companion.command_servo_hack()
end

function mod.field_assistance_keybind_broadcast_havoc()
	FieldAssistance.havoc.broadcast_current_assignment()
end

function FieldAssistance.update(dt)
	FieldAssistance.full_auto.update(dt)
	FieldAssistance.companion.update(dt)
	FieldAssistance.minigames.update(dt)
	FieldAssistance.havoc.update(dt)
end

function FieldAssistance.on_game_state_changed(status, state_name)
	FieldAssistance.full_auto.on_game_state_changed(status, state_name)
	FieldAssistance.companion.on_game_state_changed(status, state_name)
	FieldAssistance.minigames.on_game_state_changed(status, state_name)
	FieldAssistance.havoc.on_game_state_changed(status, state_name)
end

return FieldAssistance
