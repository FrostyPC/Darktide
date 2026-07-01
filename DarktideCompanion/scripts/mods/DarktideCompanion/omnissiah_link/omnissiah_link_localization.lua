-- Localization strings for the "Connect to The Omnissiah" AI feature module. Merged into the
-- mega-mod's central DarktideCompanion_localization.lua table.
return {
	setting_group_omnissiah_link = {
		en = "Connect to The Omnissiah",
	},
	setting_omnissiah_provider = {
		en = "AI Provider",
	},
	omnissiah_provider_claude = {
		en = "Anthropic Claude",
	},
	omnissiah_provider_openai = {
		en = "OpenAI (ChatGPT)",
	},
	omnissiah_provider_deepseek = {
		en = "DeepSeek",
	},
	omnissiah_provider_custom = {
		en = "Custom (OpenAI-compatible)",
	},
	setting_omnissiah_auto_offer = {
		en = "Auto-offer feedback after missions",
	},
	setting_omnissiah_auto_offer_tooltip = {
		en = "Automatically opens The Omnissiah alongside the Combat Meter report when a mission ends (only if an API key is already configured).",
	},
	setting_omnissiah_open = {
		en = "Open Connect to The Omnissiah",
	},

	omnissiah_view_display_name = {
		en = "The Omnissiah",
	},
	omnissiah_open_button = {
		en = "Ask the Omnissiah",
	},
	omnissiah_subtitle = {
		en = "Praise the Omnissiah - seek its wisdom on your performance, or petition it for a build.",
	},
	omnissiah_greeting = {
		en = "The machine-spirit awaits your query, operative. Request feedback on your last mission, or ask for a build suggestion below.",
	},
	omnissiah_request_placeholder = {
		en = "Describe the build you want (optional, e.g. \"tanky ogryn for high intensity\")...",
	},
	omnissiah_feedback_button = {
		en = "Mission Feedback",
	},
	omnissiah_build_button = {
		en = "Suggest Build",
	},
	omnissiah_apply_build_button = {
		en = "Apply Build",
	},
	omnissiah_setup_button = {
		en = "Rite of Connection",
	},
	omnissiah_status_thinking = {
		en = "The Omnissiah contemplates...",
	},

	-- Setup ("Rite of Connection") panel ---------------------------------------------------------

	omnissiah_setup_title = {
		en = "RITE OF CONNECTION",
	},
	omnissiah_setup_key_label = {
		en = "API Key",
	},
	omnissiah_setup_key_placeholder = {
		en = "Paste your API key here",
	},
	omnissiah_setup_model_placeholder = {
		en = "Model name (optional - leave blank for default)",
	},
	omnissiah_setup_endpoint_placeholder = {
		en = "Custom endpoint URL (only used if AI Provider = Custom)",
	},
	omnissiah_setup_save_button = {
		en = "Save & Connect",
	},
	omnissiah_setup_saved = {
		en = "Connection established. The Omnissiah is listening.",
	},
	omnissiah_setup_instructions = {
		en = [[Select your preferred AI Provider in Mod Options first (Anthropic Claude, OpenAI/ChatGPT, DeepSeek, or a Custom OpenAI-compatible endpoint), then paste that provider's API key below.

How to get a key:
- Claude (Anthropic): sign in at console.anthropic.com, open "API Keys", create a new key. Starts with "sk-ant-...".
- ChatGPT (OpenAI): sign in at platform.openai.com/api-keys, create a new secret key. Starts with "sk-...".
- DeepSeek: sign in at platform.deepseek.com, open "API Keys", create a new key.
- Custom: any OpenAI-compatible endpoint (self-hosted model, proxy, another provider) - fill in both the endpoint URL and your key.

Your key is stored locally in this mod's own settings and is sent only to the provider you selected, exactly like any other app using that provider's API. It is never sent anywhere else. You can change or remove it here at any time.

Model name is optional; leave it blank to use a sensible default for your chosen provider.]],
	},

	omnissiah_error_no_key = {
		en = "No API key configured yet. Open the Rite of Connection to set one up.",
	},
	omnissiah_error_no_endpoint = {
		en = "Custom provider selected but no endpoint URL is set. Open the Rite of Connection to add one.",
	},
	omnissiah_error_bad_response = {
		en = "The Omnissiah's response could not be understood. Check your API key and model name.",
	},
	omnissiah_error_network = {
		en = "Could not reach the AI provider. Check your connection, API key, and try again.",
	},
	omnissiah_error_no_stats = {
		en = "No mission stats recorded yet - play (or finish) a mission first, then ask for feedback.",
	},
	omnissiah_error_no_build_json = {
		en = "The Omnissiah's reply didn't include a recognizable build. Try asking again, perhaps more specifically.",
	},
	omnissiah_error_bad_build_json = {
		en = "The Omnissiah's suggested build could not be read. Try asking again.",
	},
}
