-- Auto-reconnect: remembers the server you crashed on and brings you back to it.
--  * "Reconnect" on the crash screen -> countdown on the main menu (Join now / Cancel)
--  * any other way back to the menu  -> optional "Rejoin <server>?" prompt
--  * crash-loop guard: after several crashes on the same server in a short time,
--    asks instead of rejoining automatically
--  * stale entries (game closed and reopened later) are ignored

local G = GLOBAL
local require = G.require
local json = G.json
local pcall = G.pcall

local KEY = "BetterCrashScreen"
local EXPIRE_SECONDS = 15 * 60
local LOOP_WINDOW = 5 * 60
local LOOP_MAX = 3

-- 0 = only after pressing Reconnect, 1 = also ask after any in-game crash
local MODE = GetModConfigData("autoreconnect_mode")
if MODE == nil then MODE = 1 end
local DELAY = GetModConfigData("autoreconnect_delay")
if DELAY == nil then DELAY = 5 end

local LOCAL_STRINGS = {
	en = {
		COUNTDOWN_TITLE = "Reconnecting",
		COUNTDOWN_BODY = "Rejoining \"%s\" in %d...",
		ASK_TITLE = "Rejoin server?",
		ASK_BODY = "The game crashed while you were on \"%s\".\nRejoin it now?",
		LOOP_TITLE = "Crashing repeatedly",
		LOOP_BODY = "You crashed on \"%s\" %d times in the last %d minutes.\nA mod may be crashing on join. Rejoin anyway?",
		JOIN_NOW = "Join Now",
		REJOIN = "Rejoin",
		CANCEL = "Cancel",
		UNKNOWN = "the server",
	},
	pt = {
		COUNTDOWN_TITLE = "Reconectando",
		COUNTDOWN_BODY = "Reentrando em \"%s\" em %d...",
		ASK_TITLE = "Reentrar no servidor?",
		ASK_BODY = "O jogo crashou enquanto você estava em \"%s\".\nReentrar agora?",
		JOIN_NOW = "Entrar Agora",
		REJOIN = "Reentrar",
		CANCEL = "Cancelar",
		UNKNOWN = "o servidor",
	},
	zh = {
		COUNTDOWN_TITLE = "正在重新连接",
		COUNTDOWN_BODY = "%s：%d 秒后重新加入...",
		ASK_TITLE = "重新加入服务器？",
		ASK_BODY = "你在 \"%s\" 时游戏崩溃了。\n现在重新加入吗？",
		JOIN_NOW = "立即加入",
		REJOIN = "重新加入",
		CANCEL = "取消",
		UNKNOWN = "服务器",
	},
}

local function S(key)
	local t = LOCAL_STRINGS[G.TUNING.BETTECRASHSCREEN_LANGUAGE or "en"]
	return (t and t[key]) or LOCAL_STRINGS.en[key] or key
end

--------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------

local R = {}

function R.Read()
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
	-- format used by older versions of the mod
	if d.bettercrashscr_cached_server then
		d.server = d.bettercrashscr_cached_server
		d.auto = true
		d.time = os.time()
		d.bettercrashscr_cached_server = nil
	end
	d.history = type(d.history) == "table" and d.history or {}
	return d
end

function R.Write(d)
	G.TheSim:SetPersistentString(KEY, json.encode(d), false)
end

local function CurrentListing()
	local TheNet = G.TheNet
	if not TheNet or TheNet:GetIsServer() then
		return nil -- hosts can't "rejoin" their own world
	end
	local ok, listing = pcall(function() return TheNet:GetServerListing() end)
	if ok and type(listing) == "table" and listing.guid ~= nil then
		return listing
	end
end

local function RecentCrashes(d, guid, now)
	local kept = {}
	for _, t in ipairs(d.history[tostring(guid)] or {}) do
		if now - t <= LOOP_WINDOW then
			table.insert(kept, t)
		end
	end
	return kept
end

-- Called once per crash screen while in a game.
function R.OnCrash()
	local listing = CurrentListing()
	if not listing then
		return
	end
	local now = os.time()
	local d = R.Read()
	local recent = RecentCrashes(d, listing.guid, now)
	table.insert(recent, now)
	-- drop history of other servers so the file can't grow forever
	d.history = { [tostring(listing.guid)] = recent }
	d.server, d.auto, d.time = listing, false, now
	R.Write(d)
end

-- Called by the crash screen's "Reconnect" button.
function R.Request()
	local d = R.Read()
	local listing = CurrentListing() or d.server
	if not listing then
		return
	end
	d.server, d.auto, d.time = listing, true, os.time()
	R.Write(d)
end

-- Returns the pending server (or nil) and clears it so it's handled only once.
function R.Take()
	local d = R.Read()
	local server, auto, time = d.server, d.auto, d.time
	if server == nil then
		return nil
	end
	d.server, d.auto, d.time = nil, nil, nil
	R.Write(d)

	local now = os.time()
	if type(time) ~= "number" or now - time > EXPIRE_SECONDS then
		return nil
	end
	return server, auto, #RecentCrashes(d, server.guid, now)
end

G.BCS_Reconnect = R

--------------------------------------------------------------------------
-- UI
--------------------------------------------------------------------------

local function ServerName(server)
	local name = server and server.name
	return (type(name) == "string" and name ~= "") and name or S("UNKNOWN")
end

local function DoJoin(server)
	local TheFrontEnd = G.TheFrontEnd
	G.TheMixer:SetHighPassFilter("set_music", 1000)
	TheFrontEnd:GetSound():PlaySound("dontstarve/common/lava_arena/player_joined", 0.35)
	G.JoinServer(server)
end

local function ShowCountdown(server)
	local PopupDialogScreen = require("screens/redux/popupdialog")
	local TheFrontEnd = G.TheFrontEnd
	local remaining = DELAY
	local popup
	local done = false

	local function finish(join)
		if done then return end
		done = true
		if popup.bcs_task then
			popup.bcs_task:Cancel()
			popup.bcs_task = nil
		end
		TheFrontEnd:PopScreen(popup)
		if join then
			DoJoin(server)
		end
	end

	popup = PopupDialogScreen(
		S("COUNTDOWN_TITLE"),
		string.format(S("COUNTDOWN_BODY"), ServerName(server), remaining),
		{
			{ text = S("JOIN_NOW"), cb = function() finish(true) end },
			{ text = S("CANCEL"), cb = function() finish(false) end },
		}
	)
	TheFrontEnd:PushScreen(popup)

	popup.bcs_task = popup.inst:DoPeriodicTask(1, function()
		remaining = remaining - 1
		if remaining <= 0 then
			finish(true)
		elseif popup.dialog and popup.dialog.body then
			popup.dialog.body:SetString(string.format(S("COUNTDOWN_BODY"), ServerName(server), remaining))
		end
	end)
end

local function ShowAsk(title, body, server)
	local PopupDialogScreen = require("screens/redux/popupdialog")
	local TheFrontEnd = G.TheFrontEnd
	local popup
	popup = PopupDialogScreen(title, body, {
		{ text = S("REJOIN"), cb = function() TheFrontEnd:PopScreen(popup) DoJoin(server) end },
		{ text = S("CANCEL"), cb = function() TheFrontEnd:PopScreen(popup) end },
	}, nil, "medium")
	TheFrontEnd:PushScreen(popup)
end

--------------------------------------------------------------------------
-- Hooks
--------------------------------------------------------------------------

AddClassPostConstruct("widgets/scripterrorwidget", function()
	if G.InGamePlay() then
		pcall(R.OnCrash)
	end
end)

AddClassPostConstruct("screens/redux/multiplayermainscreen", function(self)
	-- reset the muffled music from a previous rejoin attempt
	local old_OnBecomeActive = self.OnBecomeActive
	self.OnBecomeActive = function(s, ...)
		G.TheMixer:SetHighPassFilter("set_music", 0)
		return old_OnBecomeActive(s, ...)
	end

	-- A Mod Profiles change queued in-game reloads the game first; rejoin after that.
	if G.BCS_ModProfiles and G.BCS_ModProfiles.HasQueued() then
		return
	end

	local server, auto, crashes = R.Take()
	if not server then
		return
	end

	local online = G.TheNet:IsOnlineMode() and not G.TheFrontEnd:GetIsOfflineMode()
	if not online then
		return
	end
	if not auto and MODE ~= 1 then
		return
	end

	self.inst:DoTaskInTime(0.5, function()
		local name = ServerName(server)
		if crashes >= LOOP_MAX then
			ShowAsk(
				S("LOOP_TITLE"),
				string.format(S("LOOP_BODY"), name, crashes, LOOP_WINDOW / 60),
				server
			)
		elseif auto then
			if DELAY <= 0 then
				DoJoin(server)
			else
				ShowCountdown(server)
			end
		else
			ShowAsk(S("ASK_TITLE"), string.format(S("ASK_BODY"), name), server)
		end
	end)
end)
