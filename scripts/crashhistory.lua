-- Crash history: how often each mod was blamed for a crash.
-- Shown on the crash screen and in the Mod Profiles pack editor.

local G = GLOBAL
local json = G.json
local pcall = G.pcall

local KEY = "BetterCrashScreen_CrashHistory"
local KEEP_SECONDS = 30 * 24 * 3600
local MAX_PER_MOD = 50

local H = {}
local cache

local function Read()
	if cache then
		return cache
	end
	local d
	G.TheSim:GetPersistentString(KEY, function(ok, data)
		if ok and data ~= nil and data ~= "" then
			local status, decoded = pcall(json.decode, data)
			if status and type(decoded) == "table" then
				d = decoded
			end
		end
	end)
	d = d or {}
	d.mods = type(d.mods) == "table" and d.mods or {}
	cache = d
	return d
end

-- ids: list of mod folder names blamed for this crash
function H.Record(ids)
	if type(ids) ~= "table" or #ids == 0 then
		return
	end
	local d = Read()
	local now = os.time()
	for _, id in ipairs(ids) do
		local kept = {}
		for _, t in ipairs(d.mods[id] or {}) do
			if type(t) == "number" and now - t <= KEEP_SECONDS then
				table.insert(kept, t)
			end
		end
		table.insert(kept, now)
		while #kept > MAX_PER_MOD do
			table.remove(kept, 1)
		end
		d.mods[id] = kept
	end
	-- drop mods with nothing recent so the file stays small
	for id, list in pairs(d.mods) do
		if type(list) ~= "table" or #list == 0 or now - (list[#list] or 0) > KEEP_SECONDS then
			d.mods[id] = nil
		end
	end
	G.TheSim:SetPersistentString(KEY, json.encode(d), false)
end

-- Number of crashes blamed on a mod in the last `days` days (default 7).
function H.Count(id, days)
	local list = Read().mods[id]
	if type(list) ~= "table" then
		return 0
	end
	local limit = os.time() - (days or 7) * 24 * 3600
	local n = 0
	for _, t in ipairs(list) do
		if type(t) == "number" and t >= limit then
			n = n + 1
		end
	end
	return n
end

G.BCS_CrashHistory = H
