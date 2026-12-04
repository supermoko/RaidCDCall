-- RaidCDCall: engancha el clic de las lineas de ExRT > Raid Cooldowns (ExCD2).
-- link = {jugador, datosHechizo{spellID,...}, cdTotal, ultimoUso, ..., [9]=nombreMostrado, [10]=nombreHechizo}
-- Ademas del aviso de banda y el susurro, manda un mensaje de addon (RCDCALL) para que
-- quien tenga el addon vea un icono del hechizo (ver Alert.lua).
local ADDON, ns = ...

local T = {}
ns.Locales = T

T.es = {
	tab_general = "General", tab_icon = "Icono", tab_messages = "Mensajes",
	enabled = "Addon activado", enabled_d = "Activa o desactiva todo RaidCDCall.",
	raid = "Aviso de banda al hacer clic", raid_d = "Escribe el nombre y el hechizo en el chat de banda.",
	whisper = "Susurrar al jugador", whisper_d = "Le manda un susurro con el hechizo que debe tirar.",
	skipaddon = "No susurrar si ya tiene el addon", skipaddon_d = "Quien tiene RaidCDCall ya ve el icono en pantalla.",
	minimap = "Botón en el minimapa", minimap_d = "Abre esta ventana con un clic.",
	language = "Idioma", lang_auto = "Automático",
	showicon = "Mostrar icono cuando me lo piden", showicon_d = "Aparece el hechizo con el aviso de tirarlo.",
	sound = "Sonido de alerta", sound_d = "Suena un aviso de banda al recibir la alerta.",
	unlock = "Desbloquear para mover el icono", unlock_d = "Arrastra la vista previa donde quieras.",
	size = "Tamaño del icono", seconds = "Segundos visible", suf_px = " px", suf_s = " s",
	lbl_raid = "Aviso de banda", lbl_whisper = "Susurro", lbl_urgent = "Texto bajo el icono", hint_urgent = "se ve en pantalla",
	vars_info = "{player} = quien debe tirarlo   {spell} = enlace del hechizo   {caller} = quien lo pide",
	btn_test = "Probar alerta", btn_resetpos = "Reiniciar posición", btn_resetall = "Restaurar todo", btn_open = "Abrir configuración",
	mm_left = "Clic izquierdo: abrir la configuración", mm_right = "Clic derecho: mover el icono de alerta",
	mm_drag = "Arrastrar: cambiar de sitio este botón",
	def_raid = ">> {player}: usa {spell} AHORA <<",
	def_whisper = "{caller} te pide usar {spell} ahora.",
	def_urgent = "¡TÍRALO YA!",
	alert_asks = "%s te pide", preview_label = "RaidCDCall: arrastra para mover",
	p_cd = "%s tiene %s en reutilización.", p_dead = "%s está muerto.", p_nogroup = "(sin grupo: solo local)",
	p_noexrt = "No encontré ExRT > Raid Cooldowns (ExCD2); el addon no hará nada.",
	p_on = "activado", p_off = "desactivado", p_locked = "icono bloqueado",
	p_unlocked = "icono desbloqueado: arrástralo para moverlo", p_reset = "valores por defecto restaurados",
	p_lang = "idioma: %s",
	p_noperm = "Solo el líder y los ayudantes pueden pedir defensivos.",
	p_help = "/rcc (configuración)  /rcc test  /rcc move  /rcc on|off  /rcc lang es|en|ru|pt|auto  /rcc reset",
}

T.en = {
	tab_general = "General", tab_icon = "Icon", tab_messages = "Messages",
	enabled = "Addon enabled", enabled_d = "Turns all of RaidCDCall on or off.",
	raid = "Raid warning on click", raid_d = "Writes the player's name and the spell in raid chat.",
	whisper = "Whisper the player", whisper_d = "Sends a whisper with the spell they should use.",
	skipaddon = "Don't whisper if they have the addon", skipaddon_d = "Players with RaidCDCall already see the on-screen icon.",
	minimap = "Minimap button", minimap_d = "Opens this window with one click.",
	language = "Language", lang_auto = "Automatic",
	showicon = "Show icon when requested", showicon_d = "The spell appears with the call to use it.",
	sound = "Alert sound", sound_d = "Plays a raid warning sound when you get the alert.",
	unlock = "Unlock to move the icon", unlock_d = "Drag the preview wherever you like.",
	size = "Icon size", seconds = "Seconds shown", suf_px = " px", suf_s = " s",
	lbl_raid = "Raid warning", lbl_whisper = "Whisper", lbl_urgent = "Text under the icon", hint_urgent = "shown on screen",
	vars_info = "{player} = who should use it   {spell} = spell link   {caller} = who is asking",
	btn_test = "Test alert", btn_resetpos = "Reset position", btn_resetall = "Restore all", btn_open = "Open settings",
	mm_left = "Left click: open settings", mm_right = "Right click: move the alert icon",
	mm_drag = "Drag: move this button",
	def_raid = ">> {player}: use {spell} NOW <<",
	def_whisper = "{caller} asks you to use {spell} now.",
	def_urgent = "USE IT NOW!",
	alert_asks = "%s asks you", preview_label = "RaidCDCall: drag to move",
	p_cd = "%s has %s on cooldown.", p_dead = "%s is dead.", p_nogroup = "(no group: local only)",
	p_noexrt = "ExRT > Raid Cooldowns (ExCD2) not found; the addon will do nothing.",
	p_on = "enabled", p_off = "disabled", p_locked = "icon locked",
	p_unlocked = "icon unlocked: drag it to move it", p_reset = "defaults restored",
	p_lang = "language: %s",
	p_noperm = "Only the leader and assistants can call defensives.",
	p_help = "/rcc (settings)  /rcc test  /rcc move  /rcc on|off  /rcc lang es|en|ru|pt|auto  /rcc reset",
}

T.ru = {
	tab_general = "Общие", tab_icon = "Значок", tab_messages = "Сообщения",
	enabled = "Аддон включён", enabled_d = "Включает или отключает весь RaidCDCall.",
	raid = "Объявление в рейд по клику", raid_d = "Пишет в рейд-чат имя игрока и способность.",
	whisper = "Шепнуть игроку", whisper_d = "Отправляет шёпот с нужной способностью.",
	skipaddon = "Не шептать, если есть аддон", skipaddon_d = "У игроков с RaidCDCall значок уже виден на экране.",
	minimap = "Кнопка у миникарты", minimap_d = "Открывает это окно одним кликом.",
	language = "Язык", lang_auto = "Авто",
	showicon = "Показывать значок, когда просят", showicon_d = "Появляется способность с призывом применить её.",
	sound = "Звуковой сигнал", sound_d = "Звучит рейд-предупреждение при получении сигнала.",
	unlock = "Разблокировать для перемещения", unlock_d = "Перетащите предпросмотр, куда нужно.",
	size = "Размер значка", seconds = "Время показа", suf_px = " пикс.", suf_s = " с",
	lbl_raid = "Объявление в рейд", lbl_whisper = "Шёпот", lbl_urgent = "Текст под значком", hint_urgent = "виден на экране",
	vars_info = "{player} = кто должен применить   {spell} = ссылка на способность   {caller} = кто просит",
	btn_test = "Проверить сигнал", btn_resetpos = "Сбросить позицию", btn_resetall = "Сбросить всё", btn_open = "Открыть настройки",
	mm_left = "ЛКМ: открыть настройки", mm_right = "ПКМ: переместить значок сигнала",
	mm_drag = "Перетащить: сдвинуть эту кнопку",
	def_raid = ">> {player}: используй {spell} СЕЙЧАС <<",
	def_whisper = "{caller} просит тебя использовать {spell} сейчас.",
	def_urgent = "ИСПОЛЬЗУЙ СЕЙЧАС!",
	alert_asks = "%s просит", preview_label = "RaidCDCall: перетащите, чтобы переместить",
	p_cd = "У %s %s на перезарядке.", p_dead = "%s мёртв.", p_nogroup = "(нет группы: только локально)",
	p_noexrt = "ExRT > Raid Cooldowns (ExCD2) не найден; аддон ничего не будет делать.",
	p_on = "включён", p_off = "отключён", p_locked = "значок заблокирован",
	p_unlocked = "значок разблокирован: перетащите его", p_reset = "настройки по умолчанию восстановлены",
	p_lang = "язык: %s",
	p_noperm = "Запрашивать защитные способности могут только лидер и помощники.",
	p_help = "/rcc (настройки)  /rcc test  /rcc move  /rcc on|off  /rcc lang es|en|ru|pt|auto  /rcc reset",
}

T.pt = {
	tab_general = "Geral", tab_icon = "Ícone", tab_messages = "Mensagens",
	enabled = "Addon ativado", enabled_d = "Ativa ou desativa todo o RaidCDCall.",
	raid = "Aviso de raide ao clicar", raid_d = "Escreve o nome e a magia no chat da raide.",
	whisper = "Sussurrar ao jogador", whisper_d = "Envia um sussurro com a magia que ele deve usar.",
	skipaddon = "Não sussurrar se já tem o addon", skipaddon_d = "Quem tem o RaidCDCall já vê o ícone na tela.",
	minimap = "Botão no minimapa", minimap_d = "Abre esta janela com um clique.",
	language = "Idioma", lang_auto = "Automático",
	showicon = "Mostrar ícone quando me pedirem", showicon_d = "A magia aparece com o aviso para usá-la.",
	sound = "Som de alerta", sound_d = "Toca um aviso de raide ao receber o alerta.",
	unlock = "Desbloquear para mover o ícone", unlock_d = "Arraste a prévia para onde quiser.",
	size = "Tamanho do ícone", seconds = "Segundos visível", suf_px = " px", suf_s = " s",
	lbl_raid = "Aviso de raide", lbl_whisper = "Sussurro", lbl_urgent = "Texto sob o ícone", hint_urgent = "aparece na tela",
	vars_info = "{player} = quem deve usar   {spell} = link da magia   {caller} = quem pede",
	btn_test = "Testar alerta", btn_resetpos = "Redefinir posição", btn_resetall = "Restaurar tudo", btn_open = "Abrir configurações",
	mm_left = "Clique esquerdo: abrir configurações", mm_right = "Clique direito: mover o ícone de alerta",
	mm_drag = "Arrastar: mudar este botão de lugar",
	def_raid = ">> {player}: use {spell} AGORA <<",
	def_whisper = "{caller} pede para você usar {spell} agora.",
	def_urgent = "USE AGORA!",
	alert_asks = "%s pede", preview_label = "RaidCDCall: arraste para mover",
	p_cd = "%s está com %s em recarga.", p_dead = "%s está morto.", p_nogroup = "(sem grupo: apenas local)",
	p_noexrt = "ExRT > Raid Cooldowns (ExCD2) não encontrado; o addon não fará nada.",
	p_on = "ativado", p_off = "desativado", p_locked = "ícone bloqueado",
	p_unlocked = "ícone desbloqueado: arraste-o para movê-lo", p_reset = "valores padrão restaurados",
	p_lang = "idioma: %s",
	p_noperm = "Apenas o líder e os assistentes podem pedir defensivos.",
	p_help = "/rcc (configurações)  /rcc test  /rcc move  /rcc on|off  /rcc lang es|en|ru|pt|auto  /rcc reset",
}

local BY_CLIENT = { esES = "es", esMX = "es", enUS = "en", enGB = "en", ruRU = "ru", ptBR = "pt", ptPT = "pt" }

ns.lang = BY_CLIENT[GetLocale()] or "en"

ns.L = setmetatable({}, {
	__index = function(_, key)
		local cur = T[ns.lang]
		return (cur and cur[key]) or T.en[key] or key
	end,
})

-- code: "auto", "es", "en", "ru" o "pt".
function ns.SetLanguage(code)
	if code and code ~= "auto" and T[code] then
		ns.lang = code
	else
		ns.lang = BY_CLIENT[GetLocale()] or "en"
	end
	if ns.ApplyLanguage then ns.ApplyLanguage() end
end

-- Fuente con cirilico: la de Blizzard solo lo trae en clientes ruRU.
function ns.Font()
	if ns.lang == "ru" and GetLocale() ~= "ruRU" then
		return string.char(70) .. "onts" .. string.char(92) .. "ARIALN.TTF"
	end
	return STANDARD_TEXT_FONT
end

-- Mensajes editables: vacio = texto por defecto del idioma activo.
local DEFAULT_KEY = { raidMsg = "def_raid", whisperMsg = "def_whisper", urgentText = "def_urgent" }
function ns.DefaultMsg(key) return ns.L[DEFAULT_KEY[key]] end
function ns.Msg(key)
	local v = ns.db[key]
	if v and v ~= "" then return v end
	return ns.DefaultMsg(key)
end

---------------------------------------------------------------------------
local PREFIX = "|cff00ccff[RaidCDCall]|r "
local MSG_PREFIX = "RCDCALL"

-- Los textos editables ("") siguen el idioma activo (ver Locale.lua).
local DEFAULTS = {
	enabled = true,
	raid = true,
	whisper = true,
	whisperSkipAddon = true,
	showIcon = true,
	sound = true,
	showMinimap = true,
	minimapAngle = 215,
	locked = true,
	iconSize = 64,
	duration = 15,
	throttle = 3,
	language = "auto",
	raidMsg = "",
	whisperMsg = "",
	urgentText = "",
}
ns.DEFAULTS = DEFAULTS

-- Versiones anteriores guardaban el texto por defecto en espanol.
local OLD_DEFAULTS = {
	raidMsg = ">> {player}: usa {spell} AHORA <<",
	whisperMsg = "{caller} te pide usar {spell} ahora.",
	urgentText = "¡TÍRALO YA!",
}

function ns.Print(msg) DEFAULT_CHAT_FRAME:AddMessage(PREFIX .. msg) end
local Print = ns.Print

local function Fill(tpl, player, spell, caller)
	return (tpl:gsub("{player}", function() return player end)
		:gsub("{spell}", function() return spell end)
		:gsub("{caller}", function() return caller end))
end

local function ShortName(name) return (name:gsub("%-.+$", "")) end
ns.ShortName = ShortName

local lastSent = {}
local users = {}	-- jugadores que respondieron al HELLO (tienen el addon)

local function CanWarn()
	if UnitIsGroupLeader then
		return UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")
	end
	return (IsRaidLeader and IsRaidLeader()) or (IsRaidOfficer and IsRaidOfficer())
end

-- Solo el lider y los ayudantes pueden pedir un defensivo (en solitario no hay a quien molestar).
local function MayCall()
	return not IsInGroup() or CanWarn()
end

-- Lo mismo, visto desde quien recibe: el mensaje de addon lo manda "sender".
local function SenderMayCall(sender)
	local name = ShortName(sender)
	if name == UnitName("player") then return MayCall() end
	if IsInRaid() then
		for i = 1, GetNumGroupMembers() do
			local n, rank = GetRaidRosterInfo(i)
			if n and ShortName(n) == name then return (rank or 0) >= 1 end
		end
		return false
	end
	return UnitIsGroupLeader(name) and true or false
end

local function RaidChannel()
	if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then return "INSTANCE_CHAT" end
	if IsInRaid() then return "RAID" end
	if IsInGroup() then return "PARTY" end
end

-- IDs del hechizo principal y de sus variantes por especializacion (spellData[3..7]).
local function SpellIDList(spellData)
	local seen, list = {}, {}
	local function add(id)
		if id and not seen[id] then seen[id] = true; list[#list + 1] = id end
	end
	add(spellData[1])
	for l = 3, 7 do
		if spellData[l] then add(spellData[l][1]) end
	end
	return table.concat(list, ",")
end

local function OnLineClick(self)
	local db, L = ns.db, ns.L
	if not db.enabled then return end
	local line = self:GetParent()
	local link = line and line.link
	if not link then return end
	if not MayCall() then
		Print(L.p_noperm)
		return
	end

	local player, spellData, cd, started, spellName = link[1], link[2], link[3], link[4], link[10]
	local spellID = spellData and spellData[1]
	if not player or not spellName then return end

	-- En CD: ExRT ya manda el tiempo restante; aqui no avisamos.
	if cd and started and (started + cd - GetTime()) > 0 then
		Print(L.p_cd:format(ShortName(player), spellName))
		return
	end
	if line.isDead then
		Print(L.p_dead:format(ShortName(player)))
		return
	end

	local key = player .. (spellID or spellName)
	local now = GetTime()
	if lastSent[key] and now - lastSent[key] < db.throttle then return end
	lastSent[key] = now

	local caller = UnitName("player")
	local spellText = spellID and GetSpellLink(spellID) or spellName
	local shown = link[9] or ShortName(player)
	local target = ShortName(player)

	if db.raid then
		local channel = RaidChannel()
		local text = Fill(ns.Msg("raidMsg"), shown, spellText, caller)
		if channel == "RAID" and CanWarn() then
			channel = "RAID_WARNING"
		end
		if channel then
			SendChatMessage(text, channel)
		else
			Print(text .. " " .. L.p_nogroup)
		end
	end

	-- Icono para quien tenga el addon (el propio jugador tambien recibe su mensaje).
	local ids = spellData and SpellIDList(spellData) or ""
	local channel = RaidChannel()
	if channel then
		SendAddonMessage(MSG_PREFIX, table.concat({ "A", target, ids, caller }, ";"), channel)
	elseif target == caller then
		ns.ShowAlert(ids, caller)
	end

	if db.whisper and target ~= caller and not (db.whisperSkipAddon and users[target]) then
		SendChatMessage(Fill(ns.Msg("whisperMsg"), shown, spellText, caller), "WHISPER", nil, player)
	end
end

-- ExRT vuelve a poner el OnClick de cada linea (SetScript) cada vez que recarga sus
-- columnas, p. ej. al abrir su configuracion; eso borra un HookScript. Por eso se
-- envuelve el manejador actual y se vuelve a envolver si ExRT lo cambia.
local wrappers = {}

local function WrapLines()
	local cd2 = GExRTExCD2Global
	if not (cd2 and cd2.frame and cd2.frame.colFrame) then return false end
	for _, col in ipairs(cd2.frame.colFrame) do
		for _, line in ipairs(col.lines) do
			local btn = line.clickFrame
			if btn then
				local current = btn:GetScript("OnClick")
				if not wrappers[btn] or current ~= wrappers[btn] then
					local wrapper = function(self, ...)
						if current then current(self, ...) end
						OnLineClick(self)
					end
					wrappers[btn] = wrapper
					btn:SetScript("OnClick", wrapper)
				end
			end
		end
	end
	return true
end

-- ExCD2 solo muestra clickFrame si "Click en linea" esta activo en cada columna.
local function EnableLineClick()
	local cd2, v = GExRTExCD2Global, VExRT and VExRT.ExCD2
	if not (cd2 and v and v.colSet) then return false end
	local changed
	for i = 1, cd2.db.maxColumns + 1 do
		local set = v.colSet[i]
		if set and not set.methodsLineClick then
			set.methodsLineClick = true
			changed = true
		end
	end
	if changed and cd2.ReloadAllSplits then cd2:ReloadAllSplits() end
	return true
end

local function EnsureHooked()
	EnableLineClick()
	WrapLines()
end

local function StartWatching()
	local cd2 = GExRTExCD2Global
	if hooksecurefunc and cd2 and cd2.ReloadAllSplits then
		hooksecurefunc(cd2, "ReloadAllSplits", EnsureHooked)
	end
	-- Respaldo por si ExRT cambia el OnClick por otro camino.
	local ticker, acc = CreateFrame("Frame"), 0
	ticker:SetScript("OnUpdate", function(_, elapsed)
		acc = acc + elapsed
		if acc >= 0.5 then
			acc = 0
			EnsureHooked()
		end
	end)
end

local lastHello = 0
local function Hello()
	local channel = RaidChannel()
	if channel and GetTime() - lastHello > 10 then
		lastHello = GetTime()
		SendAddonMessage(MSG_PREFIX, "H", channel)
	end
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("GROUP_ROSTER_UPDATE")
f:RegisterEvent("CHAT_MSG_ADDON")
f:SetScript("OnEvent", function(_, event, a1, a2, a3, a4)
	if event == "ADDON_LOADED" and a1 == ADDON then
		RaidCDCallDB = RaidCDCallDB or {}
		local db = RaidCDCallDB
		for k, v in pairs(DEFAULTS) do
			if db[k] == nil then db[k] = v end
		end
		for k, v in pairs(OLD_DEFAULTS) do
			if db[k] == v then db[k] = "" end
		end
		ns.db = db
		ns.SetLanguage(db.language)
	elseif event == "PLAYER_LOGIN" then
		if RegisterAddonMessagePrefix then RegisterAddonMessagePrefix(MSG_PREFIX) end
		ns.InitAlerts()
		Hello()
		local cd2 = GExRTExCD2Global
		if not (cd2 and cd2.frame and cd2.frame.colFrame) then
			Print(ns.L.p_noexrt)
			return
		end
		StartWatching()
		EnsureHooked()
	elseif event == "GROUP_ROSTER_UPDATE" then
		Hello()
	elseif event == "CHAT_MSG_ADDON" then
		local prefix, msg, _, sender = a1, a2, a3, a4
		if prefix ~= MSG_PREFIX or not msg or not sender then return end
		local who = ShortName(sender)
		local kind = msg:sub(1, 1)
		if kind == "H" or kind == "R" then
			users[who] = true
			if kind == "H" and who ~= UnitName("player") then
				SendAddonMessage(MSG_PREFIX, "R", "WHISPER", sender)
			end
		elseif kind == "A" and ns.db.enabled then
			local _, target, ids, caller = strsplit(";", msg)
			if target and ShortName(target) == UnitName("player") and SenderMayCall(sender) then
				ns.ShowAlert(ids, caller or who)
			end
		end
	end
end)

SLASH_RAIDCDCALL1, SLASH_RAIDCDCALL2 = "/rcc", "/raidcdcall"
SlashCmdList.RAIDCDCALL = function(msg)
	local db, L = ns.db, ns.L
	local cmd, rest = msg:match("^(%S*)%s*(.-)$")
	cmd = cmd:lower()
	if cmd == "" or cmd == "config" then
		ns.ToggleConfig()
	elseif cmd == "test" then
		ns.TestAlert()
	elseif cmd == "move" then
		ns.SetLocked(not db.locked)
		Print(db.locked and L.p_locked or L.p_unlocked)
		ns.RefreshConfig()
	elseif cmd == "on" or cmd == "off" then
		db.enabled = (cmd == "on")
		Print(db.enabled and L.p_on or L.p_off)
	elseif cmd == "lang" then
		rest = rest:lower()
		if rest == "auto" or (ns.Locales and ns.Locales[rest]) then
			db.language = rest
			ns.SetLanguage(rest)
			Print(L.p_lang:format(rest))
			ns.RefreshConfig()
		else
			Print(L.p_help)
		end
	elseif cmd == "reset" then
		for k, v in pairs(DEFAULTS) do db[k] = v end
		db.point, db.relPoint, db.x, db.y = nil, nil, nil, nil
		ns.SetLanguage(db.language)
		ns.ApplySettings()
		Print(ns.L.p_reset)
	else
		Print(L.p_help)
	end
end
