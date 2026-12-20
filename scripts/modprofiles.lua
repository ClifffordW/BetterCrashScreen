-- Mod Profiles: save, load, download, export and import named sets of mods
-- (with their configuration) from the Mods screen.

local G = GLOBAL
local require = G.require
local json = G.json
local pcall = G.pcall

local Screen = require("widgets/screen")
local Widget = require("widgets/widget")
local Text = require("widgets/text")
local TEMPLATES = require("widgets/redux/templates")
local PopupDialogScreen = require("screens/redux/popupdialog")

local THIS_MOD = modname
local SAVE_KEY = "BetterCrashScreen_ModProfiles"
local PENDING_KEY = "BetterCrashScreen_PendingModConfigs"
local EXPORT_PREFIX = "BCS_ModProfile_"

--------------------------------------------------------------------------
-- Strings
--------------------------------------------------------------------------

local LOCAL_STRINGS = {
	en = {
		BUTTON = "Mod Profiles",
		TITLE = "Mod Profiles",
		NAME_PROMPT = "Profile name, or paste a share code / exported file name",
		SAVE = "Save Current",
		SAVE_PACK = "Save",
		IMPORT = "Import",
		CLOSE = "Close",
		LOAD = "Load",
		DOWNLOAD = "Download",
		EXPORT = "Export",
		DELETE = "Delete",
		EMPTY = "No saved profiles yet.\nType a name and press \"Save Current\".",
		ROW_INFO = "%d mods, %d missing",
		ROW_INFO_MIM = "%d mods (+%d MiM), %d missing",
		NEED_NAME = "Type a profile name first.",
		OVERWRITE_TITLE = "Overwrite profile?",
		OVERWRITE_BODY = "A profile named \"%s\" already exists. Replace it with your currently enabled mods?",
		SAVED = "Saved \"%s\" (%d mods).",
		LOAD_TITLE = "Load \"%s\"?",
		LOAD_BODY = "Enable the profile's mods and apply its saved settings.\n%d missing mod(s) will be subscribed and downloaded.\nThe game reloads afterwards.",
		LOAD_REPLACE = "Replace",
		LOAD_ADD = "Add",
		CANCEL = "Cancel",
		DOWNLOADED = "Subscribed to %d missing mod(s). Steam downloads them in the background.",
		NOTHING_MISSING = "All mods of \"%s\" are already installed.",
		NOT_WORKSHOP = "%d local mod(s) cannot be downloaded:\n%s",
		EXPORTED = "Exported to:\n%s\nShare code (workshop IDs) is in the same file.",
		EXPORT_FAIL = "Export failed.",
		DELETE_TITLE = "Delete \"%s\"?",
		DELETE_BODY = "This only removes the saved profile. Your mods stay as they are.",
		IMPORTED = "Imported \"%s\" (%d mods).",
		IMPORT_FAIL = "Nothing to import. Paste a share code (workshop IDs or links), exported JSON, or the name of an exported file.",
		OK = "OK",
		SAVE_COPY = "Save as Copy",
		PIN = "Pin to top",
		UNPIN = "Unpin",
		SORT_ADDED = "Sort: Added",
		SORT_NAME = "Sort: Name",
		SORT_RECENT = "Sort: Recent",
		SORT_MODS = "Sort: Size",
		USED = "used %s",
		AGO_NOW = "just now",
		AGO_MIN = "%dm ago",
		AGO_HOUR = "%dh ago",
		AGO_DAY = "%dd ago",
		LOAD_PREVIEW = "Add: enables %d mod(s).\nReplace: enables %d and disables %d.\n%d missing mod(s) will be downloaded. The game reloads afterwards.",
		LOAD_PREVIEW_MIM = "Menu mods: enables %d, Replace also disables %d.",
		IMPORT_COLLECTION = "Import Collection",
		COLLECTION_NEED_ID = "Paste a Steam Workshop collection link (or its ID) first.",
		COLLECTION_FAIL = "Couldn't read that collection (%s). Check the link, or that it's public.",
		NEW_PACK = "New Pack",
		NEW_TITLE = "New Pack",
		EDIT_TITLE = "Edit Pack",
		PACK_NAME = "Pack name",
		SEARCH = "Search mods...",
		SELECT_ENABLED = "All Enabled",
		SELECT_NONE = "Clear",
		SAVE_COUNT = "Save (%d)",
		CONFIGURE = "Configure (changes the mod's real settings)",
		STATUS_MISSING = "Not installed",
		STATUS_ENABLED = "Enabled",
		STATUS_SAVED = "settings saved",
		EDIT = "Edit pack",
		UPDATE = "Overwrite with current mods",
		UPDATE_TITLE = "Overwrite \"%s\"?",
		UPDATE_BODY = "Replace this pack's mods and settings with the mods you have enabled right now?",
		OVERWRITE_PACK_BODY = "A pack named \"%s\" already exists. Replace it?",
		ACTIVE = "Active",
		RESTORE_TAG = "Auto re-enable",
		TAB_PACKS = "My Packs",
		TAB_SNAPSHOTS = "Snapshots",
		TAB_SHARE = "Share",
		TAB_MODS = "Mods",
		TAB_MIM = "Menu Mods",
		KEEP = "Keep (move to My Packs)",
		KEPT = "\"%s\" moved to My Packs.",
		OPEN_FOLDER = "Open Folder",
		SNAPSHOTS_INFO = "Automatic backups made before \"Disable & Reload\" on the crash screen and before Go Vanilla. Only the newest 3 are kept.",
		EMPTY_SNAPSHOTS = "No snapshots yet.",
		SHARE_INFO = "Import: paste a share code (workshop IDs or links), the contents of an exported .json file, or the exported file's name, then press Import. For a collection link, use Import Collection.\n\nExport: use the folder icon on a pack in My Packs. The file is written to your DST folder (Open Folder) and contains a share code you can send to friends.",
		VANILLA = "Go Vanilla",
		VANILLA_TITLE = "Play without mods?",
		VANILLA_BODY = "Disables every mod except Better Crash Screen and reloads.\nYour current setup is saved as a \"Before vanilla\" pack so you can load it back.",
		QUEUED_TITLE = "Queued",
		QUEUED_LOAD = "\"%s\" will be loaded when you return to the main menu.",
		QUEUED_VANILLA = "Mods will be turned off when you return to the main menu.",
		CANCEL_QUEUED = "Cancel Queued",
		QUEUE_CANCELLED = "The queued change was cancelled.",
		QUEUED_TAG = "Queued",
		STATUS_CRASHES = "crashed %dx this week",
	},
	pt = {
		BUTTON = "Perfis de Mods",
		TITLE = "Perfis de Mods",
		NAME_PROMPT = "Nome do perfil, ou cole um código / nome de arquivo exportado",
		SAVE = "Salvar Atual",
		SAVE_PACK = "Salvar",
		IMPORT = "Importar",
		CLOSE = "Fechar",
		LOAD = "Carregar",
		DOWNLOAD = "Baixar",
		EXPORT = "Exportar",
		DELETE = "Excluir",
		EMPTY = "Nenhum pacote salvo ainda.\nDigite um nome e clique em \"Salvar Atual\".",
		ROW_INFO = "%d mods, %d faltando",
		ROW_INFO_MIM = "%d mods (+%d MiM), %d faltando",
		NEED_NAME = "Digite um nome primeiro.",
		OVERWRITE_TITLE = "Substituir?",
		SAVED = "\"%s\" salvo (%d mods).",
		LOAD_TITLE = "Carregar \"%s\"?",
		LOAD_REPLACE = "Substituir",
		LOAD_ADD = "Adicionar",
		CANCEL = "Cancelar",
		DOWNLOADED = "Inscrito em %d mod(s) faltando. A Steam baixa em segundo plano.",
		NOTHING_MISSING = "Todos os mods de \"%s\" já estão instalados.",
		NOT_WORKSHOP = "%d mod(s) locais não podem ser baixados:\n%s",
		EXPORTED = "Exportado para:\n%s\nO código de compartilhamento está no mesmo arquivo.",
		EXPORT_FAIL = "Falha ao exportar.",
		DELETE_TITLE = "Excluir \"%s\"?",
		DELETE_BODY = "Isso só remove o pacote salvo. Seus mods continuam como estão.",
		IMPORTED = "\"%s\" importado (%d mods).",
		IMPORT_FAIL = "Nada para importar. Cole um código (IDs ou links da oficina), o JSON exportado ou o nome de um arquivo exportado.",
		OK = "OK",
		SAVE_COPY = "Salvar Cópia",
		PIN = "Fixar no topo",
		UNPIN = "Desafixar",
		SORT_ADDED = "Ordem: Adição",
		SORT_NAME = "Ordem: Nome",
		SORT_RECENT = "Ordem: Recente",
		SORT_MODS = "Ordem: Tamanho",
		USED = "usado %s",
		AGO_NOW = "agora",
		AGO_MIN = "há %dmin",
		AGO_HOUR = "há %dh",
		AGO_DAY = "há %dd",
		LOAD_PREVIEW = "Adicionar: ativa %d mod(s).\nSubstituir: ativa %d e desativa %d.\n%d mod(s) faltando serão baixados. O jogo recarrega depois.",
		LOAD_PREVIEW_MIM = "Mods do menu: ativa %d, Substituir também desativa %d.",
		IMPORT_COLLECTION = "Importar Coleção",
		COLLECTION_NEED_ID = "Cole primeiro o link (ou ID) de uma coleção da Oficina Steam.",
		COLLECTION_FAIL = "Não foi possível ler essa coleção (%s). Verifique o link ou se ela é pública.",
		NEW_PACK = "Novo Pacote",
		NEW_TITLE = "Novo Pacote",
		EDIT_TITLE = "Editar Pacote",
		PACK_NAME = "Nome do pacote",
		SEARCH = "Buscar mods...",
		SELECT_ENABLED = "Ativados",
		SELECT_NONE = "Limpar",
		SAVE_COUNT = "Salvar (%d)",
		CONFIGURE = "Configurar (altera as configurações reais do mod)",
		STATUS_MISSING = "Não instalado",
		STATUS_ENABLED = "Ativado",
		STATUS_SAVED = "configurações salvas",
		EDIT = "Editar pacote",
		UPDATE = "Substituir pelos mods atuais",
		UPDATE_TITLE = "Substituir \"%s\"?",
		UPDATE_BODY = "Substituir os mods e configurações deste pacote pelos mods ativados agora?",
		OVERWRITE_PACK_BODY = "Já existe um pacote chamado \"%s\". Substituir?",
		ACTIVE = "Ativo",
		RESTORE_TAG = "Reativação automática",
		TAB_PACKS = "Meus Pacotes",
		TAB_SNAPSHOTS = "Backups",
		TAB_SHARE = "Compartilhar",
		TAB_MODS = "Mods",
		TAB_MIM = "Mods do Menu",
		KEEP = "Manter (mover para Meus Pacotes)",
		KEPT = "\"%s\" movido para Meus Pacotes.",
		OPEN_FOLDER = "Abrir Pasta",
		SNAPSHOTS_INFO = "Backups automáticos feitos antes de \"Desativar e Recarregar\" na tela de crash e antes do Modo Vanilla. Só os 3 mais recentes são mantidos.",
		EMPTY_SNAPSHOTS = "Nenhum backup ainda.",
		SHARE_INFO = "Importar: cole um código (IDs ou links da oficina), o conteúdo de um .json exportado ou o nome do arquivo, e clique em Importar. Links de coleção: use Importar Coleção.\n\nExportar: use o ícone de pasta em um pacote de Meus Pacotes. O arquivo vai para a pasta do DST (Abrir Pasta) e contém um código para enviar a amigos.",
		VANILLA = "Modo Vanilla",
		VANILLA_TITLE = "Jogar sem mods?",
		VANILLA_BODY = "Desativa todos os mods exceto o Better Crash Screen e recarrega.\nSua configuração atual é salva como \"Before vanilla\" para você carregar de volta.",
		QUEUED_TITLE = "Agendado",
		QUEUED_LOAD = "\"%s\" será carregado quando você voltar ao menu principal.",
		QUEUED_VANILLA = "Os mods serão desativados quando você voltar ao menu principal.",
		CANCEL_QUEUED = "Cancelar Agendado",
		QUEUE_CANCELLED = "A alteração agendada foi cancelada.",
		QUEUED_TAG = "Agendado",
		STATUS_CRASHES = "crashou %dx esta semana",
	},
	zh = {
		BUTTON = "模组配置档",
		TITLE = "模组配置档",
		NAME_PROMPT = "配置档名称，或粘贴分享码 / 导出的文件名",
		SAVE = "保存当前",
		SAVE_PACK = "保存",
		IMPORT = "导入",
		CLOSE = "关闭",
		LOAD = "加载",
		DOWNLOAD = "下载",
		EXPORT = "导出",
		DELETE = "删除",
		EMPTY = "还没有保存的模组包。\n输入名称并点击\"保存当前\"。",
		ROW_INFO = "%d 个模组，缺少 %d 个",
		ROW_INFO_MIM = "%d 个模组（+%d MiM），缺少 %d 个",
		NEED_NAME = "请先输入名称。",
		OVERWRITE_TITLE = "覆盖？",
		SAVED = "已保存\"%s\"（%d 个模组）。",
		LOAD_TITLE = "加载\"%s\"？",
		LOAD_REPLACE = "替换",
		LOAD_ADD = "添加",
		CANCEL = "取消",
		DOWNLOADED = "已订阅 %d 个缺失的模组，Steam 会在后台下载。",
		NOTHING_MISSING = "\"%s\"的所有模组都已安装。",
		NOT_WORKSHOP = "%d 个本地模组无法下载：\n%s",
		EXPORTED = "已导出到：\n%s\n同一文件中包含分享码。",
		EXPORT_FAIL = "导出失败。",
		DELETE_TITLE = "删除\"%s\"？",
		DELETE_BODY = "只会删除保存的模组包，你的模组保持不变。",
		IMPORTED = "已导入\"%s\"（%d 个模组）。",
		IMPORT_FAIL = "没有可导入的内容。请粘贴分享码（创意工坊 ID 或链接）、导出的 JSON 或导出文件的名称。",
		OK = "确定",
		SAVE_COPY = "另存副本",
		PIN = "置顶",
		UNPIN = "取消置顶",
		SORT_ADDED = "排序：添加",
		SORT_NAME = "排序：名称",
		SORT_RECENT = "排序：最近",
		SORT_MODS = "排序：数量",
		USED = "%s使用",
		AGO_NOW = "刚刚",
		AGO_MIN = "%d 分钟前",
		AGO_HOUR = "%d 小时前",
		AGO_DAY = "%d 天前",
		LOAD_PREVIEW = "添加：启用 %d 个模组。\n替换：启用 %d 个并禁用 %d 个。\n将下载 %d 个缺失的模组，之后游戏会重新加载。",
		LOAD_PREVIEW_MIM = "菜单模组：启用 %d 个，替换时还会禁用 %d 个。",
		IMPORT_COLLECTION = "导入合集",
		COLLECTION_NEED_ID = "请先粘贴 Steam 创意工坊合集的链接（或 ID）。",
		COLLECTION_FAIL = "无法读取该合集（%s）。请检查链接，或确认合集是公开的。",
		NEW_PACK = "新建模组包",
		NEW_TITLE = "新建模组包",
		EDIT_TITLE = "编辑模组包",
		PACK_NAME = "模组包名称",
		SEARCH = "搜索模组...",
		SELECT_ENABLED = "已启用的",
		SELECT_NONE = "清除",
		SAVE_COUNT = "保存（%d）",
		CONFIGURE = "设置（会修改模组的实际设置）",
		STATUS_MISSING = "未安装",
		STATUS_ENABLED = "已启用",
		STATUS_SAVED = "已保存设置",
		EDIT = "编辑模组包",
		UPDATE = "用当前模组覆盖",
		UPDATE_TITLE = "覆盖\"%s\"？",
		UPDATE_BODY = "用你现在启用的模组和设置替换这个模组包？",
		OVERWRITE_PACK_BODY = "已存在名为\"%s\"的模组包，要替换吗？",
		ACTIVE = "当前",
		RESTORE_TAG = "自动重新启用",
		TAB_PACKS = "我的模组包",
		TAB_SNAPSHOTS = "快照",
		TAB_SHARE = "分享",
		TAB_MODS = "模组",
		TAB_MIM = "菜单模组",
		KEEP = "保留（移到我的模组包）",
		KEPT = "\"%s\"已移到我的模组包。",
		OPEN_FOLDER = "打开文件夹",
		SNAPSHOTS_INFO = "在崩溃页面点击\"禁用并重载\"之前以及进入原版模式之前自动创建的备份，只保留最新的 3 个。",
		EMPTY_SNAPSHOTS = "还没有快照。",
		SHARE_INFO = "导入：粘贴分享码（创意工坊 ID 或链接）、导出的 .json 内容或导出文件名，然后点击导入。合集链接请用\"导入合集\"。\n\n导出：点击我的模组包中某个包的文件夹图标。文件会保存到 DST 文件夹（打开文件夹），其中包含可发给好友的分享码。",
		VANILLA = "原版模式",
		VANILLA_TITLE = "不使用模组游玩？",
		VANILLA_BODY = "禁用除 Better Crash Screen 外的所有模组并重新加载。\n当前配置会保存为\"Before vanilla\"包，方便之后恢复。",
		QUEUED_TITLE = "已排队",
		QUEUED_LOAD = "返回主菜单时将加载\"%s\"。",
		QUEUED_VANILLA = "返回主菜单时将禁用所有模组。",
		CANCEL_QUEUED = "取消排队",
		QUEUE_CANCELLED = "已取消排队的更改。",
		QUEUED_TAG = "已排队",
		STATUS_CRASHES = "本周崩溃 %d 次",
	},
}

local LANG = G.TUNING.BETTECRASHSCREEN_LANGUAGE or "en"
local function S(key)
	local t = LOCAL_STRINGS[LANG]
	return (t and t[key]) or LOCAL_STRINGS.en[key] or key
end

--------------------------------------------------------------------------
-- Storage
--------------------------------------------------------------------------

local function ReadJSON(key)
	local result
	G.TheSim:GetPersistentString(key, function(ok, data)
		if ok and data ~= nil and data ~= "" then
			local status, decoded = pcall(json.decode, data)
			if status and type(decoded) == "table" then
				result = decoded
			end
		end
	end)
	return result
end

local function WriteJSON(key, tbl, cb)
	G.TheSim:SetPersistentString(key, json.encode(tbl), false, cb)
end

local Profiles = {}

-- autoenable.lua offers to re-enable mods on the main menu from this list. It mirrors the
-- active pack while "auto re-enable" is on (data.auto_enable), and is empty otherwise.
local LEGACY_SAVED_KEY = "BetterCrashScreen_EnabledMods"
local SAVED_MODS_NAME = "Saved Mods"

local function FindRestore(data)
	if data.auto_enable and data.active then
		return Profiles.Find(data, data.active)
	end
end

function Profiles.Load()
	local data = ReadJSON(SAVE_KEY)
	if not data or type(data.profiles) ~= "table" then
		data = { version = 1, profiles = {} }
	end
	-- Bring over a list saved with the old "Save Mods" button (once).
	if data.auto_enable == nil then
		local legacy = ReadJSON(LEGACY_SAVED_KEY)
		local ids = legacy and legacy.bettercrashscr_enabledmods
		if type(ids) == "table" and next(ids) ~= nil then
			local p = { name = SAVED_MODS_NAME, created = os.time(), mods = {}, mim = {} }
			for _, id in ipairs(ids) do
				if id ~= THIS_MOD then
					table.insert(p.mods, { id = id, name = G.KnownModIndex:GetModFancyName(id) })
				end
			end
			if type(legacy.bettercrashscr_mimenabledmods) == "table" then
				p.mim = legacy.bettercrashscr_mimenabledmods
			end
			local _, idx = Profiles.Find(data, SAVED_MODS_NAME)
			if idx then
				data.profiles[idx] = p
			else
				table.insert(data.profiles, 1, p)
			end
			data.active = SAVED_MODS_NAME
			data.auto_enable = true
		end
	end
	return data
end

function Profiles.Save(data, cb)
	if data.auto_enable == nil then
		data.auto_enable = false
	end
	local restore = FindRestore(data)
	local ids, mim = {}, {}
	if restore then
		for _, m in ipairs(restore.mods or {}) do
			table.insert(ids, m.id)
		end
		mim = restore.mim or {}
	end
	WriteJSON(LEGACY_SAVED_KEY, { bettercrashscr_enabledmods = ids, bettercrashscr_mimenabledmods = mim })
	WriteJSON(SAVE_KEY, data, cb)
end

-- The pack the main menu re-enables from, or nil.
function Profiles.GetSavedMods()
	return (FindRestore(Profiles.Load()))
end

function Profiles.IsAutoEnableOn()
	return FindRestore(Profiles.Load()) ~= nil
end

-- Mods screen button: turn auto re-enable on/off for the active pack.
-- With no active pack, turning it on saves the current mods as "Saved Mods" and uses that.
function Profiles.SetAutoEnable(on)
	local data = Profiles.Load()
	data.auto_enable = on and true or false
	if on and not (data.active and Profiles.Find(data, data.active)) then
		local p = Profiles.Capture(SAVED_MODS_NAME)
		local _, idx = Profiles.Find(data, SAVED_MODS_NAME)
		if idx then
			data.profiles[idx] = p
		else
			table.insert(data.profiles, 1, p)
		end
		data.active = SAVED_MODS_NAME
	end
	Profiles.Save(data)
	return data.auto_enable, data.active
end

function Profiles.Find(data, name)
	for i, p in ipairs(data.profiles) do
		if p.name == name then
			return p, i
		end
	end
end

local function GetModConfig(id)
	local KnownModIndex = G.KnownModIndex
	if not KnownModIndex:DoesModExistAnyVersion(id) then
		return nil
	end
	local options = KnownModIndex:LoadModConfigurationOptions(id, true)
	if type(options) ~= "table" then
		return nil
	end
	local cfg, any = {}, false
	for _, opt in ipairs(options) do
		if type(opt) == "table" and opt.name and opt.name ~= "" and opt.saved ~= nil then
			cfg[opt.name] = opt.saved
			any = true
		end
	end
	return any and cfg or nil
end

local function ApplyModConfig(id, cfg)
	local KnownModIndex = G.KnownModIndex
	if type(cfg) ~= "table" or not KnownModIndex:DoesModExistAnyVersion(id) then
		return false
	end
	local options = KnownModIndex:LoadModConfigurationOptions(id, true)
	if type(options) ~= "table" then
		return false
	end
	local changed = false
	for _, opt in ipairs(options) do
		if type(opt) == "table" and opt.name and cfg[opt.name] ~= nil then
			opt.saved = cfg[opt.name]
			changed = true
		end
	end
	if changed then
		KnownModIndex:SaveConfigurationOptions(function() end, id, options, true)
	end
	return true
end

-- Snapshot the currently enabled mods (and their settings) into a profile.
function Profiles.Capture(name)
	local KnownModIndex = G.KnownModIndex
	local profile = { name = name, created = os.time(), mods = {}, mim = {} }

	for _, id in ipairs(KnownModIndex:GetModsToLoad()) do
		-- in-game, a server's mods are temporarily enabled; they aren't yours
		if id ~= THIS_MOD and not KnownModIndex:IsModTempEnabled(id) then
			table.insert(profile.mods, {
				id = id,
				name = KnownModIndex:GetModFancyName(id),
				config = GetModConfig(id),
			})
		end
	end

	if KnownModIndex.GetMiMMods then
		local mim = KnownModIndex:GetMiMMods()
		if type(mim) == "table" then
			profile.mim_config = {}
			for id in pairs(mim) do
				table.insert(profile.mim, id)
				profile.mim_config[id] = GetModConfig(id)
			end
		end
	end

	return profile
end

-- Mods In Menu (workshop 2415978456) adds these to KnownModIndex when it is enabled.
function Profiles.HasMiM()
	local KnownModIndex = G.KnownModIndex
	return KnownModIndex.GetMiMMods ~= nil and KnownModIndex.MiMEnable ~= nil
end

-- Same test Mods In Menu uses: a mod can run in the menu if it has modclientmain.lua.
local function IsMenuCapable(id)
	local ok, exists = pcall(function()
		return G.kleifileexists(G.MODS_ROOT .. id .. "/modclientmain.lua")
	end)
	return ok and exists and true or false
end

local function IsWorkshopId(id)
	return type(id) == "string" and id:match("^workshop%-%d+$") ~= nil
end

function Profiles.Missing(profile)
	local KnownModIndex = G.KnownModIndex
	local missing = {}
	local function check(id)
		if not KnownModIndex:DoesModExistAnyVersion(id) then
			table.insert(missing, id)
		end
	end
	for _, m in ipairs(profile.mods or {}) do
		check(m.id)
	end
	for _, id in ipairs(profile.mim or {}) do
		check(id)
	end
	return missing
end

-- Subscribe to every missing workshop mod; returns (subscribed, local_missing_names)
function Profiles.Download(profile)
	local subscribed, local_missing = 0, {}
	for _, id in ipairs(Profiles.Missing(profile)) do
		if IsWorkshopId(id) then
			G.TheSim:SubscribeToMod(id)
			subscribed = subscribed + 1
		else
			table.insert(local_missing, id)
		end
	end
	return subscribed, local_missing
end

-- Mods that are not downloaded yet get their settings applied on a later boot.
local function StorePendingConfigs(pending)
	if next(pending) == nil then
		return
	end
	local existing = ReadJSON(PENDING_KEY) or {}
	for id, cfg in pairs(pending) do
		existing[id] = cfg
	end
	WriteJSON(PENDING_KEY, existing)
end

function Profiles.ApplyPendingConfigs()
	local pending = ReadJSON(PENDING_KEY)
	if not pending or next(pending) == nil then
		return
	end
	local remaining, changed = {}, false
	for id, cfg in pairs(pending) do
		if ApplyModConfig(id, cfg) then
			changed = true
		else
			remaining[id] = cfg
		end
	end
	if changed then
		WriteJSON(PENDING_KEY, remaining)
	end
end

-- replace = true disables every enabled mod that isn't part of the profile.
function Profiles.Apply(profile, replace)
	local KnownModIndex = G.KnownModIndex
	local wanted = {}
	for _, m in ipairs(profile.mods or {}) do
		wanted[m.id] = true
	end

	if replace then
		for _, id in ipairs(KnownModIndex:GetModsToLoad()) do
			if id ~= THIS_MOD and not wanted[id] then
				KnownModIndex:Disable(id)
			end
		end
	end

	Profiles.Download(profile)

	local pending = {}
	for _, m in ipairs(profile.mods or {}) do
		KnownModIndex:Enable(m.id)
		if m.config and not ApplyModConfig(m.id, m.config) then
			pending[m.id] = m.config
		end
	end
	StorePendingConfigs(pending)

	if Profiles.HasMiM() then
		local wanted_mim = {}
		for _, id in ipairs(profile.mim or {}) do
			wanted_mim[id] = true
		end
		if replace and KnownModIndex.MiMDisable then
			local current = KnownModIndex:GetMiMMods()
			for id in pairs(type(current) == "table" and current or {}) do
				if not wanted_mim[id] then
					KnownModIndex:MiMDisable(id)
				end
			end
		end
		local mim_pending = {}
		for _, id in ipairs(profile.mim or {}) do
			KnownModIndex:MiMEnable(id)
			local cfg = profile.mim_config and profile.mim_config[id]
			if cfg and not ApplyModConfig(id, cfg) then
				mim_pending[id] = cfg
			end
		end
		StorePendingConfigs(mim_pending)
	end
end

local MAX_AUTO_SNAPSHOTS = 3

-- Saves the current setup as an automatic pack (only the newest few are kept).
function Profiles.Snapshot(label)
	local data = Profiles.Load()
	local profile = Profiles.Capture(label .. " " .. os.date("%Y-%m-%d %H:%M:%S"))
	profile.auto = true
	table.insert(data.profiles, profile)

	-- keep only the newest few automatic snapshots
	local autos = 0
	for i = #data.profiles, 1, -1 do
		if data.profiles[i].auto then
			autos = autos + 1
			if autos > MAX_AUTO_SNAPSHOTS then
				table.remove(data.profiles, i)
			end
		end
	end
	Profiles.Save(data)
	return profile
end

-- Called by the crash screen before it disables mods, so the setup can be restored.
function Profiles.SnapshotBeforeCrash()
	return Profiles.Snapshot("Before crash")
end

function Profiles.SetActive(name)
	local data = Profiles.Load()
	data.active = name
	local p = name and Profiles.Find(data, name)
	if p then
		p.last_used = os.time()
	end
	Profiles.Save(data)
end

-- In-game changes are queued and applied on the next visit to the main menu,
-- because mods are only loaded when the game starts.
function Profiles.Queue(entry)
	local data = Profiles.Load()
	data.queued = entry
	Profiles.Save(data)
end

function Profiles.GetQueued()
	return Profiles.Load().queued
end

function Profiles.HasQueued()
	return Profiles.GetQueued() ~= nil
end

function Profiles.TakeQueued()
	local data = Profiles.Load()
	local q = data.queued
	if q ~= nil then
		data.queued = nil
		Profiles.Save(data)
	end
	return q
end

-- Runs a queued change; returns true if mods changed (caller reloads).
function Profiles.ApplyQueued(q)
	if type(q) ~= "table" then
		return false
	end
	if q.action == "vanilla" then
		Profiles.GoVanilla()
		return true
	elseif q.action == "load" then
		local p = Profiles.Find(Profiles.Load(), q.name)
		if p then
			Profiles.Apply(p, q.replace)
			Profiles.SetActive(p.name)
			return true
		end
	end
	return false
end

-- What loading a pack would change (for the confirmation popup).
function Profiles.Diff(profile)
	local KnownModIndex = G.KnownModIndex
	local d = { enable = 0, disable = 0, download = 0, mim_enable = 0, mim_disable = 0 }
	local wanted = {}
	for _, m in ipairs(profile.mods or {}) do
		wanted[m.id] = true
		if not KnownModIndex:IsModEnabled(m.id) then
			d.enable = d.enable + 1
		end
	end
	for _, id in ipairs(KnownModIndex:GetModsToLoad()) do
		if id ~= THIS_MOD and not wanted[id] and not KnownModIndex:IsModTempEnabled(id) then
			d.disable = d.disable + 1
		end
	end
	for _, id in ipairs(Profiles.Missing(profile)) do
		if IsWorkshopId(id) then
			d.download = d.download + 1
		end
	end
	if Profiles.HasMiM() then
		local wanted_mim = {}
		for _, id in ipairs(profile.mim or {}) do
			wanted_mim[id] = true
			if not KnownModIndex:IsMiMEnabled(id) then
				d.mim_enable = d.mim_enable + 1
			end
		end
		local current = KnownModIndex:GetMiMMods()
		for id in pairs(type(current) == "table" and current or {}) do
			if not wanted_mim[id] then
				d.mim_disable = d.mim_disable + 1
			end
		end
	end
	return d
end

-- Disable every mod except this one (current setup is snapshotted first).
function Profiles.GoVanilla()
	local KnownModIndex = G.KnownModIndex
	Profiles.Snapshot("Before vanilla")
	Profiles.SetActive(nil)
	for _, id in ipairs(KnownModIndex:GetModsToLoad()) do
		if id ~= THIS_MOD then
			KnownModIndex:Disable(id)
		end
	end
	if KnownModIndex.GetMiMMods and KnownModIndex.MiMDisable then
		local mim = KnownModIndex:GetMiMMods()
		if type(mim) == "table" then
			for id in pairs(mim) do
				KnownModIndex:MiMDisable(id)
			end
		end
	end
end

-- Rows for the pack editor: every installed mod plus the pack's own (even if missing).
-- menu = true builds the Mods In Menu list (menu-capable mods, profile.mim).
function Profiles.BuildEditorItems(profile, menu)
	local KnownModIndex = G.KnownModIndex
	local in_pack, items, seen = {}, {}, {}
	if menu then
		for _, id in ipairs(profile and profile.mim or {}) do
			in_pack[id] = { id = id, config = profile.mim_config and profile.mim_config[id] }
		end
	else
		for _, m in ipairs(profile and profile.mods or {}) do
			in_pack[m.id] = m
		end
	end
	local function add(id)
		if id == THIS_MOD or seen[id] then
			return
		end
		local installed = KnownModIndex:DoesModExistAnyVersion(id) and true or false
		local pm = in_pack[id]
		if not pm and (not installed or (menu and not IsMenuCapable(id))) then
			return
		end
		local enabled
		if menu then
			enabled = installed and KnownModIndex:IsMiMEnabled(id)
		else
			enabled = installed and KnownModIndex:IsModEnabled(id)
		end
		seen[id] = true
		table.insert(items, {
			id = id,
			name = (installed and KnownModIndex:GetModFancyName(id)) or (pm and pm.name) or id,
			installed = installed,
			enabled = enabled and true or false,
			checked = pm ~= nil,
			config = pm and pm.config or nil,
			configurable = installed and KnownModIndex:HasModConfigurationOptions(id) and true or false,
		})
	end
	for _, id in ipairs(KnownModIndex:GetModNames()) do
		add(id)
	end
	for id in pairs(in_pack) do
		add(id)
	end
	table.sort(items, function(a, b)
		if a.checked ~= b.checked then return a.checked end
		if a.enabled ~= b.enabled then return a.enabled end
		return tostring(a.name):lower() < tostring(b.name):lower()
	end)
	return items
end

local function ConfigFor(it)
	local config = it.config
	-- newly added or reconfigured mods take their current settings
	if it.installed and (it.reconfigure or config == nil) then
		config = GetModConfig(it.id)
	end
	return config
end

-- mim_items = nil keeps the original pack's Mods In Menu list unchanged.
function Profiles.FromEditorItems(name, items, original, mim_items)
	local profile = {
		name = name,
		created = original and original.created or os.time(),
		mods = {},
		mim = original and original.mim or {},
		mim_config = original and original.mim_config or nil,
		pinned = original and original.pinned or nil,
		last_used = original and original.last_used or nil,
	}
	if mim_items then
		profile.mim, profile.mim_config = {}, {}
		for _, it in ipairs(mim_items) do
			if it.checked then
				table.insert(profile.mim, it.id)
				profile.mim_config[it.id] = ConfigFor(it)
			end
		end
	end
	for _, it in ipairs(items) do
		if it.checked then
			table.insert(profile.mods, { id = it.id, name = it.name, config = ConfigFor(it) })
		end
	end
	return profile
end

--------------------------------------------------------------------------
-- Export / import
--------------------------------------------------------------------------

local function SafeFileName(name)
	return (name:gsub("[^%w%-_]", "_"))
end

local function ShareCode(profile)
	local ids = {}
	for _, m in ipairs(profile.mods or {}) do
		if IsWorkshopId(m.id) then
			table.insert(ids, (m.id:gsub("workshop%-", "")))
		end
	end
	return table.concat(ids, ",")
end

function Profiles.Export(profile, cb)
	local file = EXPORT_PREFIX .. SafeFileName(profile.name) .. ".json"
	local out = {
		bcs_mod_profile = 1,
		sharecode = ShareCode(profile),
		profile = profile,
	}
	G.TheSim:SetPersistentString("../" .. file, json.encode(out), false, function(success)
		if cb then
			cb(success ~= false, file)
		end
	end)
end

local function ProfileFromExport(decoded)
	if type(decoded) ~= "table" then
		return nil
	end
	local p = decoded.profile or decoded
	if type(p) == "table" and type(p.mods) == "table" then
		p.mim = type(p.mim) == "table" and p.mim or {}
		return p
	end
end

-- Steam Workshop collection -> pack. Uses Steam's public GetCollectionDetails API.
function Profiles.FetchCollection(collection_id, cb)
	local url = "https://api.steampowered.com/ISteamRemoteStorage/GetCollectionDetails/v1/"
	local body = "collectioncount=1&publishedfileids%5B0%5D=" .. collection_id
	G.TheSim:QueryServer(url, function(result, is_successful, result_code)
		if not is_successful or result_code ~= 200 then
			cb(nil, "HTTP " .. tostring(result_code))
			return
		end
		local ok, decoded = pcall(json.decode, result)
		local details = ok and type(decoded) == "table" and decoded.response
			and decoded.response.collectiondetails and decoded.response.collectiondetails[1]
		if type(details) ~= "table" or type(details.children) ~= "table" then
			cb(nil, "not a collection")
			return
		end
		local mods = {}
		for _, child in ipairs(details.children) do
			-- filetype 0 = item; 2 = a nested collection (skipped)
			if child.publishedfileid and (child.filetype == nil or tonumber(child.filetype) == 0) then
				local id = "workshop-" .. tostring(child.publishedfileid)
				table.insert(mods, { id = id, name = G.KnownModIndex:GetModFancyName(id) })
			end
		end
		if #mods == 0 then
			cb(nil, "empty collection")
			return
		end
		cb({ name = "Collection " .. collection_id, created = os.time(), mods = mods, mim = {} })
	end, "POST", body)
end

-- Accepts: an exported file name, exported JSON, or a list of workshop IDs / links.
function Profiles.Import(text, fallback_name)
	text = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if text == "" then
		return nil
	end

	-- 1. exported file in the DST user folder
	local fname = text
	if not fname:find("%.json$") then
		fname = EXPORT_PREFIX .. SafeFileName(fname) .. ".json"
	end
	local from_file = ProfileFromExport(ReadJSON("../" .. fname))
	if from_file then
		return from_file
	end

	-- 2. pasted JSON
	if text:sub(1, 1) == "{" then
		local ok, decoded = pcall(json.decode, text)
		local p = ok and ProfileFromExport(decoded)
		if p then
			return p
		end
	end

	-- 3. share code: any run of 6+ digits is a workshop ID
	local mods, seen = {}, {}
	for digits in text:gmatch("%d%d%d%d%d%d+") do
		local id = "workshop-" .. digits
		if not seen[id] then
			seen[id] = true
			table.insert(mods, { id = id, name = G.KnownModIndex:GetModFancyName(id) })
		end
	end
	if #mods > 0 then
		return { name = fallback_name, created = os.time(), mods = mods, mim = {} }
	end
end

--------------------------------------------------------------------------
-- UI
--------------------------------------------------------------------------

local function Notify(title, body)
	G.TheFrontEnd:PushScreen(PopupDialogScreen(title, body, {
		{ text = S("OK"), cb = function() G.TheFrontEnd:PopScreen() end },
	}))
end

local function Confirm(title, body, buttons)
	G.TheFrontEnd:PushScreen(PopupDialogScreen(title, body, buttons, nil, "medium"))
end

local function Trim(s)
	return ((s or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function IconButton(parent, tex, hover, x, fn)
	local b = parent:AddChild(TEMPLATES.IconButton("images/button_icons.xml", tex, hover, false, false, fn))
	b:SetScale(0.75)
	b:SetPosition(x, 0)
	return b
end

-- Same textures TEMPLATES.StandardCheckbox uses, so recycled rows can be re-set.
local function SetCheckboxState(cb, checked)
	if checked then
		cb:SetTextures("images/global_redux.xml", "checkbox_normal_check.tex", "checkbox_focus_check.tex", "checkbox_normal.tex", nil, nil, { 1, 1 }, { 0, 0 })
	else
		cb:SetTextures("images/global_redux.xml", "checkbox_normal.tex", "checkbox_focus.tex", "checkbox_normal_check.tex", nil, nil, { 1, 1 }, { 0, 0 })
	end
end

local WINDOW_W, WINDOW_H = 860, 530

local function BaseWindow(self, title, bottom_buttons)
	self.black = self:AddChild(TEMPLATES.BackgroundTint())
	self.root = self:AddChild(TEMPLATES.ScreenRoot())
	self.dialog = self.root:AddChild(TEMPLATES.CurlyWindow(WINDOW_W, WINDOW_H, title, bottom_buttons, 230))
	-- CurlyWindow is drawn at 0.7 scale; our content lives in the same space.
	self.content = self.dialog:AddChild(Widget("content"))
end

local function TextEntry(parent, width, prompt, initial)
	local e = parent:AddChild(TEMPLATES.StandardSingleLineTextEntry("", width, 50, G.CHATFONT, 28, prompt))
	e.textbox:SetTextLengthLimit(4096)
	if initial and initial ~= "" then
		e.textbox:SetString(initial) -- also hides the grey prompt
	end
	return e
end

-- Shrink a button's label if it's wider than the button (long tab names, translations).
local function FitButtonText(btn)
	if not (btn and btn.text and btn.image and btn.image.GetSize) then
		return
	end
	local iw = btn.image:GetSize()
	local tw = btn.text:GetRegionSize()
	local scale = (btn.image_scale and btn.image_scale[1]) or 1
	local size = btn.size or btn.text.size
	if iw and tw and size and tw > 0 then
		local maxw = iw * scale * 0.8
		if tw > maxw then
			btn:SetTextSize(math.max(14, math.floor(size * maxw / tw)))
		end
	end
end

local function Tabs(parent, items)
	local HeaderTabs = require("widgets/redux/headertabs")
	local tabs = parent:AddChild(HeaderTabs(items))
	for _, btn in ipairs(tabs.menu.items) do
		pcall(FitButtonText, btn)
	end
	tabs:SetPosition(0, 232)
	return tabs
end

--------------------------------------------------------------------------
-- Pack editor: pick mods with checkboxes, optionally configure them
--------------------------------------------------------------------------

local EDIT_ROW_W, EDIT_ROW_H = 760, 48

local ModPackEditorScreen = G.Class(Screen, function(self, parent_screen, profile)
	Screen._ctor(self, "BCS_ModPackEditorScreen")
	self.parent_screen = parent_screen
	self.ingame = G.InGamePlay()
	self.original = profile
	self.mod_items = Profiles.BuildEditorItems(profile)
	self.mim_items = Profiles.HasMiM() and Profiles.BuildEditorItems(profile, true) or nil
	self.items = self.mod_items

	local buttons = { { text = S("SAVE_PACK"), cb = function() self:OnSave() end } }
	if profile then
		table.insert(buttons, { text = S("SAVE_COPY"), cb = function() self:OnSave(true) end })
	end
	table.insert(buttons, { text = S("CANCEL"), cb = function() self:Close() end })
	BaseWindow(self, profile and S("EDIT_TITLE") or S("NEW_TITLE"), buttons)
	if self.dialog.actions then
		for _, b in ipairs(self.dialog.actions.items) do
			pcall(FitButtonText, b)
		end
	end
	self.save_button = self.dialog.actions and self.dialog.actions.items[1]

	if self.mim_items then
		self.tabs = Tabs(self.content, {
			{ text = S("TAB_MODS"), cb = function() self:SetList(self.mod_items) end },
			{ text = S("TAB_MIM"), cb = function() self:SetList(self.mim_items) end },
		})
	end

	self.name_entry = TextEntry(self.content, 780, S("PACK_NAME"), profile and profile.name or "")
	self.name_entry:SetPosition(0, 175)

	self.search = TextEntry(self.content, 440, S("SEARCH"))
	self.search:SetPosition(-160, 115)
	self.search.textbox.OnTextInputted = function() self:ApplyFilter() end
	self.search.textbox.OnTextEntered = function() self:ApplyFilter() end

	local function small_button(label, x, fn)
		local b = self.content:AddChild(TEMPLATES.StandardButton(fn, label, { 150, 50 }))
		b:SetPosition(x, 115)
		return b
	end
	small_button(S("SELECT_ENABLED"), 165, function() self:SelectWhere(function(it) return it.enabled end) end)
	small_button(S("SELECT_NONE"), 320, function() self:SelectWhere(function() return false end) end)

	self:BuildList()
	self:ApplyFilter()
	self.default_focus = self.name_entry
end)

function ModPackEditorScreen:BuildList()
	local screen = self
	local function RowCtor(context, index)
		local w = Widget("pack_row")
		w.bg = w:AddChild(TEMPLATES.ListItemBackground_Static(EDIT_ROW_W, EDIT_ROW_H))

		w.check = w:AddChild(TEMPLATES.StandardCheckbox(function()
			if not w.item then return false end
			w.item.checked = not w.item.checked
			screen:UpdateCount()
			return w.item.checked
		end, 34, false))
		w.check:SetPosition(-350, 0)

		w.name = w:AddChild(Text(G.CHATFONT, 24, "", G.UICOLOURS.WHITE))
		w.name:SetHAlign(G.ANCHOR_LEFT)
		w.name:SetRegionSize(430, 30)
		w.name:SetPosition(-100, 0)

		w.status = w:AddChild(Text(G.CHATFONT, 18, "", G.UICOLOURS.GOLD))
		w.status:SetHAlign(G.ANCHOR_RIGHT)
		w.status:SetRegionSize(200, 30)
		w.status:SetPosition(215, 0)

		w.configure = IconButton(w, "configure_mod.tex", S("CONFIGURE"), 345, function()
			if w.item then screen:Configure(w.item) end
		end)
		w.configure:SetScale(0.55)

		w.focus_forward = w.check
		return w
	end

	local function RowApply(context, w, item, index)
		w.item = item
		if not item then
			w:Hide()
			return
		end
		w:Show()
		SetCheckboxState(w.check, item.checked)
		w.name:SetTruncatedString(item.name, 430, nil, true)

		local status = {}
		if not item.installed then
			table.insert(status, S("STATUS_MISSING"))
		elseif item.enabled then
			table.insert(status, S("STATUS_ENABLED"))
		end
		if item.config then
			table.insert(status, S("STATUS_SAVED"))
		end
		local crashes = 0
		if G.BCS_CrashHistory then
			local ok, n = pcall(G.BCS_CrashHistory.Count, item.id, 7)
			crashes = ok and n or 0
		end
		if crashes > 0 then
			table.insert(status, string.format(S("STATUS_CRASHES"), crashes))
		end
		w.status:SetString(table.concat(status, ", "))
		w.status:SetColour((item.installed and crashes == 0) and G.UICOLOURS.GOLD or G.UICOLOURS.RED)

		if item.configurable and not screen.ingame then
			w.configure:Show()
		else
			w.configure:Hide()
		end
	end

	self.list = self.content:AddChild(TEMPLATES.ScrollingGrid({}, {
		widget_width = EDIT_ROW_W,
		widget_height = EDIT_ROW_H + 4,
		num_visible_rows = 5,
		num_columns = 1,
		item_ctor_fn = RowCtor,
		apply_fn = RowApply,
		scrollbar_offset = 20,
		scrollbar_height_offset = -60,
		peek_percent = 0,
		force_peek = true,
	}))
	self.list:SetPosition(0, -75)
end

function ModPackEditorScreen:SetList(items)
	self.items = items
	self.list:ResetScroll()
	self:ApplyFilter()
end

function ModPackEditorScreen:ApplyFilter()
	local q = Trim(self.search.textbox:GetString()):lower()
	local shown = {}
	for _, it in ipairs(self.items) do
		if q == "" or it.name:lower():find(q, 1, true) or it.id:lower():find(q, 1, true) then
			table.insert(shown, it)
		end
	end
	self.list:SetItemsData(shown)
	self:UpdateCount()
end

function ModPackEditorScreen:SelectWhere(pred)
	for _, it in ipairs(self.items) do
		it.checked = pred(it) and true or false
	end
	self.list:RefreshView()
	self:UpdateCount()
end

function ModPackEditorScreen:UpdateCount()
	local n = 0
	for _, list in ipairs({ self.mod_items, self.mim_items or {} }) do
		for _, it in ipairs(list) do
			if it.checked then n = n + 1 end
		end
	end
	if self.save_button and self.save_button.SetText then
		self.save_button:SetText(string.format(S("SAVE_COUNT"), n))
	end
	return n
end

function ModPackEditorScreen:Configure(item)
	-- This edits the mod's real settings; we re-read them when the pack is saved.
	item.reconfigure = true
	item.checked = true
	self.list:RefreshView()
	self:UpdateCount()

	-- Go through the Mods tab so mods that replace the settings screen
	-- (e.g. Configs Extended) open their own version.
	local modsscreen = self.parent_screen and self.parent_screen.modsscreen
	local tab = modsscreen and modsscreen.mods_page
	if tab and tab.ConfigureSelectedMod then
		local old_name, old_cfg = tab.currentmodname, tab.modconfigable
		tab.currentmodname, tab.modconfigable = item.id, true
		local ok = pcall(tab.ConfigureSelectedMod, tab)
		tab.currentmodname, tab.modconfigable = old_name, old_cfg
		if ok then
			return
		end
	end
	local ModConfigurationScreen = require("screens/redux/modconfigurationscreen")
	G.TheFrontEnd:PushScreen(ModConfigurationScreen(item.id, true))
end

function ModPackEditorScreen:OnSave(as_copy)
	local name = Trim(self.name_entry.textbox:GetString())
	if name == "" then
		Notify(S("TITLE"), S("NEED_NAME"))
		return
	end
	local data = Profiles.Load()
	local profile = Profiles.FromEditorItems(name, self.mod_items, self.original, self.mim_items)
	local orig_idx
	if as_copy then
		-- a copy never replaces anything: pick a free name
		local base, n = name, 1
		while Profiles.Find(data, name) do
			n = n + 1
			name = base .. " (" .. n .. ")"
		end
		profile.name, profile.created, profile.pinned, profile.last_used = name, os.time(), nil, nil
	else
		local _
		_, orig_idx = Profiles.Find(data, self.original and self.original.name or "\0")
	end
	local existing, idx = Profiles.Find(data, name)

	local function commit()
		if orig_idx then
			data.profiles[orig_idx] = profile
			-- renamed onto another pack's name: the other one is replaced
			if idx and idx ~= orig_idx then
				table.remove(data.profiles, idx)
			end
		elseif idx then
			data.profiles[idx] = profile
		else
			table.insert(data.profiles, profile)
		end
		if not as_copy and self.original and data.active == self.original.name then
			data.active = name
		end
		Profiles.Save(data, function()
			self:Close()
			if self.parent_screen and self.parent_screen.Refresh then
				self.parent_screen:Refresh()
			end
		end)
	end

	if existing and existing ~= (orig_idx and data.profiles[orig_idx]) then
		Confirm(S("OVERWRITE_TITLE"), string.format(S("OVERWRITE_PACK_BODY"), name), {
			{ text = S("SAVE_PACK"), cb = function() G.TheFrontEnd:PopScreen() commit() end },
			{ text = S("CANCEL"), cb = function() G.TheFrontEnd:PopScreen() end },
		})
	else
		commit()
	end
end

function ModPackEditorScreen:Close()
	G.TheFrontEnd:PopScreen(self)
end

function ModPackEditorScreen:OnControl(control, down)
	if ModPackEditorScreen._base.OnControl(self, control, down) then
		return true
	end
	if not down and control == G.CONTROL_CANCEL then
		self:Close()
		return true
	end
end

--------------------------------------------------------------------------
-- Profiles list (tabs: My Packs / Snapshots / Share)
--------------------------------------------------------------------------

local ROW_W, ROW_H = 760, 70
local VISIBLE_ROWS = 4

local TAB_PACKS, TAB_SNAPSHOTS, TAB_SHARE = 1, 2, 3

local ModProfilesScreen = G.Class(Screen, function(self, modsscreen)
	Screen._ctor(self, "BCS_ModProfilesScreen")
	self.modsscreen = modsscreen
	self.ingame = G.InGamePlay()
	self.queued = Profiles.GetQueued()
	self.data = Profiles.Load()
	self.tab = TAB_PACKS

	local bottom = { { text = S("VANILLA"), cb = function() self:OnVanilla() end } }
	if self.queued then
		table.insert(bottom, { text = S("CANCEL_QUEUED"), cb = function() self:OnCancelQueued() end })
	end
	table.insert(bottom, { text = S("CLOSE"), cb = function() self:Close() end })
	BaseWindow(self, S("TITLE"), bottom)
	if self.dialog.actions then
		for _, b in ipairs(self.dialog.actions.items) do
			pcall(FitButtonText, b)
		end
	end

	self.tabs = Tabs(self.content, {
		{ text = S("TAB_PACKS"), cb = function() self:SetTab(TAB_PACKS) end },
		{ text = S("TAB_SNAPSHOTS"), cb = function() self:SetTab(TAB_SNAPSHOTS) end },
		{ text = S("TAB_SHARE"), cb = function() self:SetTab(TAB_SHARE) end },
	})

	-- My Packs controls
	self.packs_panel = self.content:AddChild(Widget("packs_panel"))
	self.name_entry = TextEntry(self.packs_panel, 320, S("PACK_NAME"))
	self.name_entry:SetPosition(-230, 165)
	self.name_entry.textbox.OnTextEntered = function() self:OnSave() end
	self.sort_btn = self.packs_panel:AddChild(TEMPLATES.StandardButton(function() self:CycleSort() end, "", { 130, 50 }))
	self.sort_btn:SetPosition(5, 165)
	local save_btn = self.packs_panel:AddChild(TEMPLATES.StandardButton(function() self:OnSave() end, S("SAVE"), { 150, 50 }))
	save_btn:SetPosition(160, 165)
	local new_btn = self.packs_panel:AddChild(TEMPLATES.StandardButton(function() self:OnNewPack() end, S("NEW_PACK"), { 150, 50 }))
	new_btn:SetPosition(315, 165)

	-- Snapshots explanation
	self.snap_panel = self.content:AddChild(Widget("snap_panel"))
	local snap_info = self.snap_panel:AddChild(Text(G.CHATFONT, 22, S("SNAPSHOTS_INFO"), G.UICOLOURS.WHITE))
	snap_info:SetRegionSize(760, 60)
	snap_info:EnableWordWrap(true)
	snap_info:SetPosition(0, 165)

	-- Share tab
	self.share_panel = self.content:AddChild(Widget("share_panel"))
	self.import_entry = TextEntry(self.share_panel, 780, S("NAME_PROMPT"))
	self.import_entry:SetPosition(0, 150)
	self.import_entry.textbox.OnTextEntered = function() self:OnImport() end
	local import_btn = self.share_panel:AddChild(TEMPLATES.StandardButton(function() self:OnImport() end, S("IMPORT"), { 220, 50 }))
	import_btn:SetPosition(-240, 80)
	local coll_btn = self.share_panel:AddChild(TEMPLATES.StandardButton(function() self:OnImportCollection() end, S("IMPORT_COLLECTION"), { 220, 50 }))
	coll_btn:SetPosition(0, 80)
	local folder_btn = self.share_panel:AddChild(TEMPLATES.StandardButton(function() G.TheSim:OpenDocumentsFolder() end, S("OPEN_FOLDER"), { 220, 50 }))
	folder_btn:SetPosition(240, 80)
	for _, b in ipairs({ import_btn, coll_btn, folder_btn }) do
		pcall(FitButtonText, b)
	end
	local share_info = self.share_panel:AddChild(Text(G.CHATFONT, 22, S("SHARE_INFO"), G.UICOLOURS.WHITE))
	share_info:SetRegionSize(740, 220)
	share_info:EnableWordWrap(true)
	share_info:SetVAlign(G.ANCHOR_TOP)
	share_info:SetPosition(0, -80)

	self.empty = self.content:AddChild(Text(G.CHATFONT, 28, "", G.UICOLOURS.WHITE))
	self.empty:SetPosition(0, -40)

	local start_tab = self.data.ui_tab
	if start_tab ~= TAB_SNAPSHOTS and start_tab ~= TAB_SHARE then
		start_tab = TAB_PACKS
	end
	self.tabs:SelectButton(start_tab)
	self:UpdateSortLabel()
	self:SetTab(start_tab)
end)

local SORT_MODES = { "added", "name", "recent", "mods" }

function ModProfilesScreen:UpdateSortLabel()
	local mode = self.data.sort or "added"
	self.sort_btn:SetText(S("SORT_" .. mode:upper()))
	pcall(FitButtonText, self.sort_btn)
end

function ModProfilesScreen:CycleSort()
	local mode = self.data.sort or "added"
	local next_mode = SORT_MODES[1]
	for i, m in ipairs(SORT_MODES) do
		if m == mode then
			next_mode = SORT_MODES[i % #SORT_MODES + 1]
		end
	end
	local data = Profiles.Load()
	data.sort = next_mode
	Profiles.Save(data, function()
		self.data = data
		self:UpdateSortLabel()
		self:BuildList()
	end)
end

function ModProfilesScreen:TogglePin(profile)
	local data = Profiles.Load()
	local p = Profiles.Find(data, profile.name)
	if p then
		p.pinned = (not p.pinned) or nil
		Profiles.Save(data, function() self:Refresh() end)
	end
end

function ModProfilesScreen:SetTab(tab)
	self.tab = tab
	self.packs_panel:Hide()
	self.snap_panel:Hide()
	self.share_panel:Hide()
	if tab == TAB_PACKS then
		self.packs_panel:Show()
		self.default_focus = self.name_entry
	elseif tab == TAB_SNAPSHOTS then
		self.snap_panel:Show()
	else
		self.share_panel:Show()
		self.default_focus = self.import_entry
	end
	self:BuildList()
end

function ModProfilesScreen:VisibleProfiles()
	local out, order = {}, {}
	for i, p in ipairs(self.data.profiles) do
		local is_snapshot = p.auto and true or false
		if (self.tab == TAB_SNAPSHOTS) == is_snapshot then
			table.insert(out, p)
			order[p] = i
		end
	end
	if self.tab == TAB_SNAPSHOTS then
		table.sort(out, function(a, b) return order[a] > order[b] end) -- newest first
		return out
	end
	local mode = self.data.sort or "added"
	table.sort(out, function(a, b)
		if (a.pinned and true or false) ~= (b.pinned and true or false) then
			return a.pinned and true or false
		end
		if mode == "name" then
			return tostring(a.name):lower() < tostring(b.name):lower()
		elseif mode == "recent" then
			local ta, tb = a.last_used or 0, b.last_used or 0
			if ta ~= tb then return ta > tb end
		elseif mode == "mods" then
			local na, nb = #(a.mods or {}), #(b.mods or {})
			if na ~= nb then return na > nb end
		end
		return order[a] < order[b]
	end)
	return out
end

local function Ago(t)
	if type(t) ~= "number" then
		return nil
	end
	local s = math.max(0, os.time() - t)
	if s < 60 then
		return S("AGO_NOW")
	elseif s < 3600 then
		return string.format(S("AGO_MIN"), math.floor(s / 60))
	elseif s < 86400 then
		return string.format(S("AGO_HOUR"), math.floor(s / 3600))
	end
	return string.format(S("AGO_DAY"), math.floor(s / 86400))
end

function ModProfilesScreen:BuildList()
	if self.list then
		self.list:Kill()
		self.list = nil
	end
	self.empty:Hide()
	if self.tab == TAB_SHARE then
		return
	end

	local screen = self
	local function RowCtor(context, index)
		local w = Widget("profile_row")
		w.bg = w:AddChild(TEMPLATES.ListItemBackground_Static(ROW_W, ROW_H))

		w.title = w:AddChild(Text(G.HEADERFONT, 26, "", G.UICOLOURS.GOLD))
		w.title:SetHAlign(G.ANCHOR_LEFT)
		w.title:SetRegionSize(330, 30)
		w.title:SetPosition(-190, 12)

		w.info = w:AddChild(Text(G.CHATFONT, 20, "", G.UICOLOURS.WHITE))
		w.info:SetHAlign(G.ANCHOR_LEFT)
		w.info:SetRegionSize(330, 26)
		w.info:SetPosition(-190, -16)

		local function act(fn)
			return function()
				if w.profile then fn(w.profile) end
			end
		end
		w.pin      = IconButton(w, "owned_filter_on.tex", S("PIN"),  15,  act(function(p) screen:TogglePin(p) end))
		w.load     = IconButton(w, "join.tex",          S("LOAD"),     70,  act(function(p) screen:OnLoad(p) end))
		w.edit     = IconButton(w, "configure_mod.tex", S("EDIT"),     125, act(function(p) screen:OnEdit(p) end))
		w.update   = IconButton(w, "save.tex",          S("UPDATE"),   180, act(function(p)
			if p.auto then screen:OnKeep(p) else screen:OnOverwrite(p) end
		end))
		w.download = IconButton(w, "update.tex",        S("DOWNLOAD"), 235, act(function(p) screen:OnDownload(p) end))
		w.export   = IconButton(w, "folder.tex",        S("EXPORT"),   290, act(function(p) screen:OnExport(p) end))
		w.delete   = IconButton(w, "delete.tex",        S("DELETE"),   345, act(function(p) screen:OnDelete(p) end))

		w.focus_forward = w.load
		return w
	end

	local function RowApply(context, w, profile, index)
		w.profile = profile
		if not profile then
			w:Hide()
			return
		end
		w:Show()
		local missing = #Profiles.Missing(profile)
		local tags = ""
		if screen.data.active == profile.name then
			tags = tags .. "  [" .. S("ACTIVE") .. "]"
		end
		if screen.data.auto_enable and screen.data.active == profile.name then
			tags = tags .. "  [" .. S("RESTORE_TAG") .. "]"
		end
		if screen.queued and screen.queued.action == "load" and screen.queued.name == profile.name then
			tags = "[" .. S("QUEUED_TAG") .. "] " .. tags
		end
		w.title:SetTruncatedString(profile.name .. tags, 330, nil, true)
		if profile.auto then
			w.pin:Hide()
		else
			w.pin:Show()
			w.pin:SetHoverText(profile.pinned and S("UNPIN") or S("PIN"))
			if w.pin.icon then
				if profile.pinned then
					w.pin.icon:SetTint(1, 0.85, 0.3, 1)
				else
					w.pin.icon:SetTint(0.45, 0.45, 0.45, 1)
				end
			end
		end

		local info
		if #(profile.mim or {}) > 0 then
			info = string.format(S("ROW_INFO_MIM"), #profile.mods, #profile.mim, missing)
		else
			info = string.format(S("ROW_INFO"), #profile.mods, missing)
		end
		local ago = Ago(profile.last_used)
		if ago and not profile.auto then
			info = info .. "  ·  " .. string.format(S("USED"), ago)
		end
		w.info:SetString(info)
		w.info:SetColour(missing > 0 and G.UICOLOURS.RED or G.UICOLOURS.WHITE)
		if missing > 0 then
			w.download:Enable()
		else
			w.download:Disable()
		end
		w.update:SetHoverText(profile.auto and S("KEEP") or S("UPDATE"))
	end

	local items = self:VisibleProfiles()
	self.list = self.content:AddChild(TEMPLATES.ScrollingGrid(items, {
		widget_width = ROW_W,
		widget_height = ROW_H + 6,
		num_visible_rows = VISIBLE_ROWS,
		num_columns = 1,
		item_ctor_fn = RowCtor,
		apply_fn = RowApply,
		scrollbar_offset = 20,
		scrollbar_height_offset = -60,
		peek_percent = 0,
	}))
	self.list:SetPosition(0, -50)

	if #items == 0 then
		self.empty:SetString(self.tab == TAB_SNAPSHOTS and S("EMPTY_SNAPSHOTS") or S("EMPTY"))
		self.empty:Show()
		self.empty:MoveToFront()
	end
end

function ModProfilesScreen:Refresh()
	self.data = Profiles.Load()
	self:BuildList()
end

function ModProfilesScreen:EnteredText()
	return Trim(self.name_entry.textbox:GetString())
end

function ModProfilesScreen:OnNewPack()
	-- a brand-new pack starts empty; whatever is in the name box becomes its name
	local editor = ModPackEditorScreen(self, nil)
	local name = self:EnteredText()
	if name ~= "" then
		editor.name_entry.textbox:SetString(name)
	end
	G.TheFrontEnd:PushScreen(editor)
end

function ModProfilesScreen:OnEdit(profile)
	G.TheFrontEnd:PushScreen(ModPackEditorScreen(self, profile))
end

local function SaveCaptured(self, name)
	local data = Profiles.Load()
	local profile = Profiles.Capture(name)
	local old, idx = Profiles.Find(data, name)
	if idx then
		data.profiles[idx] = profile
	else
		table.insert(data.profiles, profile)
	end
	Profiles.Save(data, function()
		self:Refresh()
		Notify(S("TITLE"), string.format(S("SAVED"), name, #profile.mods))
	end)
end

function ModProfilesScreen:OnSave()
	local name = self:EnteredText()
	if name == "" then
		Notify(S("TITLE"), S("NEED_NAME"))
		return
	end
	if Profiles.Find(self.data, name) then
		self:OnOverwrite({ name = name })
	else
		SaveCaptured(self, name)
	end
end

function ModProfilesScreen:OnOverwrite(profile)
	Confirm(string.format(S("UPDATE_TITLE"), profile.name), S("UPDATE_BODY"), {
		{ text = S("SAVE_PACK"), cb = function() G.TheFrontEnd:PopScreen() SaveCaptured(self, profile.name) end },
		{ text = S("CANCEL"), cb = function() G.TheFrontEnd:PopScreen() end },
	})
end

-- Snapshots: move one to My Packs so it's never trimmed.
function ModProfilesScreen:OnKeep(profile)
	local data = Profiles.Load()
	local p = Profiles.Find(data, profile.name)
	if p then
		p.auto = nil
		Profiles.Save(data, function()
			self:Refresh()
			Notify(S("TITLE"), string.format(S("KEPT"), profile.name))
		end)
	end
end

function ModProfilesScreen:OnImport()
	local text = Trim(self.import_entry.textbox:GetString())
	local profile = Profiles.Import(text, "Imported " .. os.date("%Y-%m-%d %H:%M"))
	if not profile then
		Notify(S("IMPORT"), S("IMPORT_FAIL"))
		return
	end
	profile.auto = nil

	local data = Profiles.Load()
	-- never silently overwrite an existing profile
	local base, n = profile.name or "Imported", 1
	while Profiles.Find(data, profile.name) do
		n = n + 1
		profile.name = base .. " (" .. n .. ")"
	end

	table.insert(data.profiles, profile)
	Profiles.Save(data, function()
		self.import_entry.textbox:SetString("")
		self.tabs:SelectButton(TAB_PACKS)
		self:SetTab(TAB_PACKS)
		self:Refresh()
		Notify(S("IMPORT"), string.format(S("IMPORTED"), profile.name, #profile.mods))
	end)
end

function ModProfilesScreen:OnLoad(profile)
	local missing = #Profiles.Missing(profile)
	local function go(replace)
		G.TheFrontEnd:PopScreen() -- confirm dialog
		if self.ingame then
			Profiles.Queue({ action = "load", name = profile.name, replace = replace })
			self:Close()
			Notify(S("QUEUED_TITLE"), string.format(S("QUEUED_LOAD"), profile.name))
			return
		end
		Profiles.Apply(profile, replace)
		Profiles.SetActive(profile.name)
		self:Close()
		self:ReloadGame()
	end
	local d = Profiles.Diff(profile)
	local body = string.format(S("LOAD_PREVIEW"), d.enable, d.enable, d.disable, d.download)
	if d.mim_enable > 0 or d.mim_disable > 0 then
		body = body .. "\n" .. string.format(S("LOAD_PREVIEW_MIM"), d.mim_enable, d.mim_disable)
	end
	Confirm(string.format(S("LOAD_TITLE"), profile.name), body, {
		{ text = S("LOAD_REPLACE"), cb = function() go(true) end },
		{ text = S("LOAD_ADD"), cb = function() go(false) end },
		{ text = S("CANCEL"), cb = function() G.TheFrontEnd:PopScreen() end },
	})
end

function ModProfilesScreen:OnVanilla()
	Confirm(S("VANILLA_TITLE"), S("VANILLA_BODY"), {
		{
			text = S("VANILLA"),
			cb = function()
				G.TheFrontEnd:PopScreen()
				if self.ingame then
					Profiles.Queue({ action = "vanilla" })
					self:Close()
					Notify(S("QUEUED_TITLE"), S("QUEUED_VANILLA"))
					return
				end
				Profiles.GoVanilla()
				self:Close()
				self:ReloadGame()
			end,
		},
		{ text = S("CANCEL"), cb = function() G.TheFrontEnd:PopScreen() end },
	})
end

function ModProfilesScreen:ReloadGame()
	local mods_page = self.modsscreen and self.modsscreen.mods_page
	if mods_page and mods_page.Apply and mods_page.slotnum == -1 then
		-- Same path as the Mods screen's own Apply button.
		mods_page:Apply()
	else
		G.KnownModIndex:Save(function()
			G.ForceAssetReset()
			G.SimReset()
		end)
	end
end

function ModProfilesScreen:OnDownload(profile)
	local subscribed, local_missing = Profiles.Download(profile)
	local msg
	if subscribed == 0 and #local_missing == 0 then
		msg = string.format(S("NOTHING_MISSING"), profile.name)
	else
		msg = string.format(S("DOWNLOADED"), subscribed)
		if #local_missing > 0 then
			msg = msg .. "\n" .. string.format(S("NOT_WORKSHOP"), #local_missing, table.concat(local_missing, ", "))
		end
	end
	Notify(S("DOWNLOAD"), msg)
end

function ModProfilesScreen:OnExport(profile)
	Profiles.Export(profile, function(ok, file)
		if ok then
			Notify(S("EXPORT"), string.format(S("EXPORTED"), file))
		else
			Notify(S("EXPORT"), S("EXPORT_FAIL"))
		end
	end)
end

function ModProfilesScreen:OnDelete(profile)
	Confirm(string.format(S("DELETE_TITLE"), profile.name), S("DELETE_BODY"), {
		{
			text = S("DELETE"),
			cb = function()
				G.TheFrontEnd:PopScreen()
				local data = Profiles.Load()
				local _, idx = Profiles.Find(data, profile.name)
				if idx then
					table.remove(data.profiles, idx)
					if data.active == profile.name then
						data.active = nil
					end
					Profiles.Save(data, function() self:Refresh() end)
				end
			end,
		},
		{ text = S("CANCEL"), cb = function() G.TheFrontEnd:PopScreen() end },
	})
end

function ModProfilesScreen:Close()
	local data = Profiles.Load()
	if data.ui_tab ~= self.tab then
		data.ui_tab = self.tab
		Profiles.Save(data)
	end
	G.TheFrontEnd:PopScreen(self)
end

function ModProfilesScreen:OnCancelQueued()
	Profiles.Queue(nil)
	self:Close()
	Notify(S("QUEUED_TITLE"), S("QUEUE_CANCELLED"))
end

function ModProfilesScreen:OnImportCollection()
	local text = Trim(self.import_entry.textbox:GetString())
	local id = text:match("id=(%d+)") or text:match("(%d%d%d%d%d%d+)")
	if not id then
		Notify(S("IMPORT_COLLECTION"), S("COLLECTION_NEED_ID"))
		return
	end
	Profiles.FetchCollection(id, function(profile, err)
		if not profile then
			Notify(S("IMPORT_COLLECTION"), string.format(S("COLLECTION_FAIL"), tostring(err)))
			return
		end
		local data = Profiles.Load()
		local base, n = profile.name, 1
		while Profiles.Find(data, profile.name) do
			n = n + 1
			profile.name = base .. " (" .. n .. ")"
		end
		table.insert(data.profiles, profile)
		Profiles.Save(data, function()
			self.import_entry.textbox:SetString("")
			self.tabs:SelectButton(TAB_PACKS)
			self:SetTab(TAB_PACKS)
			self:Refresh()
			Notify(S("IMPORT_COLLECTION"), string.format(S("IMPORTED"), profile.name, #profile.mods))
		end)
	end)
end

function ModProfilesScreen:OnControl(control, down)
	if ModProfilesScreen._base.OnControl(self, control, down) then
		return true
	end
	if not down and control == G.CONTROL_CANCEL then
		self:Close()
		return true
	end
end

--------------------------------------------------------------------------
-- Hooks
--------------------------------------------------------------------------

AddClassPostConstruct("screens/redux/modsscreen", function(self)
	local function open()
		G.TheFrontEnd:PushScreen(ModProfilesScreen(self))
	end

	local menu = self.mods_page and self.mods_page.allmodsmenu
	if menu and menu.AddCustomItem then
		self.bcs_modprofiles = menu:AddCustomItem(
			TEMPLATES.IconButton("images/button_icons.xml", "folder.tex", S("BUTTON"), false, false, open)
		)
	else
		self.bcs_modprofiles = self.root:AddChild(
			TEMPLATES.IconButton("images/button_icons.xml", "folder.tex", S("BUTTON"), false, false, open)
		)
		self.bcs_modprofiles:SetPosition(-255, 280)
	end
end)

-- In-game: a Mod Profiles button beside the pause menu.
AddClassPostConstruct("screens/redux/pausescreen", function(self)
	if not self.proot then
		return
	end
	self.bcs_modprofiles = self.proot:AddChild(
		TEMPLATES.IconButton("images/button_icons.xml", "folder.tex", S("BUTTON"), false, false, function()
			G.TheFrontEnd:PushScreen(ModProfilesScreen(nil))
		end)
	)
	self.bcs_modprofiles:SetPosition(-230, 0)
	self.bcs_modprofiles:SetScale(0.8)
end)

-- Back on the main menu: apply what was queued in-game, then reload so it takes effect.
AddClassPostConstruct("screens/redux/multiplayermainscreen", function(self)
	local ok, q = pcall(Profiles.TakeQueued)
	if not ok or q == nil then
		return
	end
	self.inst:DoTaskInTime(0, function()
		if Profiles.ApplyQueued(q) then
			G.KnownModIndex:Save(function()
				G.ForceAssetReset()
				G.SimReset()
			end)
		end
	end)
end)

AddClassPostConstruct("screens/redux/mainscreen", function(self)
	self.inst:DoTaskInTime(0.5, function()
		Profiles.ApplyPendingConfigs()
	end)
end)

G.BCS_ModProfiles = Profiles
