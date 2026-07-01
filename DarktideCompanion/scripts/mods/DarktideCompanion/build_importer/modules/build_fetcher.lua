local mod = get_mod("DarktideCompanion")

-- ####################################################################################################################
-- ##### BuildFetcher ###################################################################################################
-- ####################################################################################################################
-- Fetches build data from a supported build-planner website (e.g. gameslantern.com/darktide) using
-- the game's own networking primitive, Managers.backend:url_request. This is the same low-level
-- entry point the game itself uses for arbitrary outbound HTTP calls (see BackendManager.url_request
-- in the decompiled source), so no extra sockets/HTTP library is required.
--
-- IMPORTANT LIMITATION: this module can only parse whatever JSON shape a given site actually
-- returns. Because there is no officially documented, stable "export API" for third-party build
-- planners, the parsing here is necessarily best-effort and may need small adjustments if a site
-- changes its response format. Treat this as a starting integration point, not a guarantee.

local BuildFetcher = {}

-- Provider definitions: each entry describes how to recognize a build URL for that site and how
-- to turn it into an API endpoint that returns JSON (as opposed to the HTML page itself).
BuildFetcher.PROVIDERS = {
	{
		id = "gameslantern",
		host_pattern = "darktide%.gameslantern%.com",
		-- Accepts URLs like https://darktide.gameslantern.com/build/<id> or .../build-editor?id=<id>
		id_pattern = "build/([%w%-]+)",
		id_query_pattern = "[?&]id=([%w%-]+)",
		api_url = function(build_id)
			return string.format("https://darktide.gameslantern.com/api/build/%s", build_id)
		end,
	},
}

function BuildFetcher.detect_provider(url)
	for _, provider in ipairs(BuildFetcher.PROVIDERS) do
		if string.find(url, provider.host_pattern) then
			return provider
		end
	end
	return nil
end

function BuildFetcher.extract_build_id(url, provider)
	local id = string.match(url, provider.id_pattern)
	if not id and provider.id_query_pattern then
		id = string.match(url, provider.id_query_pattern)
	end
	return id
end

-- Fetch raw build JSON for a given URL. Returns a Promise resolving to a decoded Lua table, or
-- rejecting with a short error string suitable for a notify() call.
function BuildFetcher.fetch(url)
	local Promise = mod:original_require("scripts/foundation/utilities/promise")

	local provider = BuildFetcher.detect_provider(url)
	if not provider then
		return Promise.rejected(mod:localize("error_unsupported_site"))
	end

	local build_id = BuildFetcher.extract_build_id(url, provider)
	if not build_id then
		return Promise.rejected(mod:localize("error_no_build_id"))
	end

	local api_url = provider.api_url(build_id)

	return Managers.backend:url_request(api_url, { method = "GET" }):next(function(response)
		local body = response and response.body
		if type(body) == "string" then
			local ok, decoded = pcall(cjson.decode, body)
			if not ok then
				return Promise.rejected(mod:localize("error_bad_response"))
			end
			return decoded
		elseif type(body) == "table" then
			return body
		end
		return Promise.rejected(mod:localize("error_bad_response"))
	end):catch(function(err)
		mod:error("(BuildImporter) fetch failed for %s: %s", api_url, tostring(err))
		return Promise.rejected(mod:localize("error_network"))
	end)
end

return BuildFetcher
