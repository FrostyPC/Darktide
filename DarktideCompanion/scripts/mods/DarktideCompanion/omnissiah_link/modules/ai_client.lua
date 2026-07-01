local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### AiClient #######################################################################################################
-- ####################################################################################################################
-- Thin, provider-agnostic HTTP client for "Connect to The Omnissiah": lets the player bring
-- their own API key for a chat-completion AI provider of their choice (Claude, ChatGPT/OpenAI,
-- DeepSeek, or any other OpenAI/Anthropic-compatible endpoint) and sends it a prompt built from
-- the player's own combat stats / build, returning free-text feedback.
--
-- Regardless of which underlying provider is configured, all responses are surfaced to the
-- player as coming from "The Omnissiah" (see omnissiah_link/omnissiah_link_localization.lua) -
-- the provider choice only changes which API this module calls under the hood.
--
-- Uses Managers.backend:url_request, the same primitive the game itself uses for arbitrary
-- outbound HTTP calls (see BackendManager.url_request), so no extra HTTP/socket library is
-- required. API keys are stored using the mod's own settings storage (mod:set/mod:get), which
-- DMF persists locally per-install; they are never sent anywhere except directly to the provider
-- endpoint the player themselves configured.

local AiClient = {}

-- ####################################################################################################################
-- ##### Provider definitions ###########################################################################################
-- ####################################################################################################################
-- Each provider describes: its API endpoint, how to shape the request body, which header carries
-- the API key, and how to pull the reply text back out of the response body. Adding a new
-- OpenAI-compatible provider (many "any AI you want" endpoints are) is usually just one more
-- entry here.

local function openai_style_request_body(model, system_prompt, user_prompt)
	return {
		model = model,
		messages = {
			{ role = "system", content = system_prompt },
			{ role = "user", content = user_prompt },
		},
		temperature = 0.7,
		max_tokens = 700,
	}
end

local function openai_style_extract_reply(body)
	local choices = body and body.choices
	local first = choices and choices[1]
	local message = first and first.message
	return message and message.content
end

AiClient.PROVIDERS = {
	claude = {
		id = "claude",
		label = "Anthropic Claude",
		default_model = "claude-3-5-sonnet-latest",
		endpoint = "https://api.anthropic.com/v1/messages",
		build_request = function(model, system_prompt, user_prompt)
			return {
				model = model,
				system = system_prompt,
				max_tokens = 700,
				messages = {
					{ role = "user", content = user_prompt },
				},
			}
		end,
		headers = function(api_key)
			return {
				["x-api-key"] = api_key,
				["anthropic-version"] = "2023-06-01",
				["content-type"] = "application/json",
			}
		end,
		extract_reply = function(body)
			local content = body and body.content
			local first = content and content[1]
			return first and first.text
		end,
	},
	openai = {
		id = "openai",
		label = "OpenAI ChatGPT",
		default_model = "gpt-4o-mini",
		endpoint = "https://api.openai.com/v1/chat/completions",
		build_request = openai_style_request_body,
		headers = function(api_key)
			return {
				["Authorization"] = "Bearer " .. api_key,
				["content-type"] = "application/json",
			}
		end,
		extract_reply = openai_style_extract_reply,
	},
	deepseek = {
		id = "deepseek",
		label = "DeepSeek",
		default_model = "deepseek-chat",
		endpoint = "https://api.deepseek.com/v1/chat/completions",
		build_request = openai_style_request_body,
		headers = function(api_key)
			return {
				["Authorization"] = "Bearer " .. api_key,
				["content-type"] = "application/json",
			}
		end,
		extract_reply = openai_style_extract_reply,
	},
	-- "Custom" covers any other OpenAI-compatible endpoint (local LLMs, proxies, other hosted
	-- providers, etc.) - the player supplies their own base URL and model name.
	custom = {
		id = "custom",
		label = "Custom (OpenAI-compatible)",
		default_model = "",
		endpoint = nil, -- resolved from the player's own setting, see AiClient.resolve_endpoint
		build_request = openai_style_request_body,
		headers = function(api_key)
			return {
				["Authorization"] = "Bearer " .. api_key,
				["content-type"] = "application/json",
			}
		end,
		extract_reply = openai_style_extract_reply,
	},
}

AiClient.PROVIDER_ORDER = { "claude", "openai", "deepseek", "custom" }

function AiClient.get_provider(provider_id)
	return AiClient.PROVIDERS[provider_id or "claude"]
end

function AiClient.resolve_endpoint(provider)
	if provider.id == "custom" then
		local custom_url = mod:get("omnissiah_custom_endpoint")
		return custom_url and custom_url ~= "" and custom_url or nil
	end
	return provider.endpoint
end

function AiClient.resolve_model(provider)
	local custom_model = mod:get("omnissiah_model")
	if custom_model and custom_model ~= "" then
		return custom_model
	end
	return provider.default_model
end

-- ####################################################################################################################
-- ##### Request ########################################################################################################
-- ####################################################################################################################

-- Sends a system/user prompt pair to the configured provider. Returns a Promise resolving to the
-- reply text, or rejecting with a short, localized error string.
function AiClient.ask(system_prompt, user_prompt)
	local Promise = mod:original_require("scripts/foundation/utilities/promise")

	local provider_id = mod:get("omnissiah_provider") or "claude"
	local provider = AiClient.get_provider(provider_id)
	local api_key = mod:get("omnissiah_api_key")

	if not api_key or api_key == "" then
		return Promise.rejected(mod:localize("omnissiah_error_no_key"))
	end

	local endpoint = AiClient.resolve_endpoint(provider)
	if not endpoint or endpoint == "" then
		return Promise.rejected(mod:localize("omnissiah_error_no_endpoint"))
	end

	local model = AiClient.resolve_model(provider)
	local body = provider.build_request(model, system_prompt, user_prompt)
	local headers = provider.headers(api_key)

	return Managers.backend:url_request(endpoint, {
		method = "POST",
		headers = headers,
		body = body,
		response_timeout_seconds = 45,
	}):next(function(response)
		local response_body = response and response.body
		if type(response_body) == "string" then
			local ok, decoded = pcall(cjson.decode, response_body)
			response_body = ok and decoded or nil
		end

		local reply = response_body and provider.extract_reply(response_body)
		if not reply or reply == "" then
			mod:error("(OmnissiahLink) unexpected response from %s: %s", provider.id, tostring(response_body))
			return Promise.rejected(mod:localize("omnissiah_error_bad_response"))
		end

		return reply
	end):catch(function(err)
		mod:error("(OmnissiahLink) request to %s failed: %s", provider.id, tostring(err))
		return Promise.rejected(mod:localize("omnissiah_error_network"))
	end)
end

return AiClient
