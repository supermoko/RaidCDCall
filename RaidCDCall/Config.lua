-- Ventana de configuracion (/rcc), boton del minimapa y entrada en Interfaz > AddOns.
local ADDON, ns = ...

local unpack = unpack or table.unpack
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end

local BS = string.char(92)
local function Path(s) return (s:gsub("/", BS)) end
local WHITE = Path("Interface/Buttons/WHITE8X8")
local LOGO = Path("Interface/AddOns/" .. ADDON .. "/Media/vorn-logo.tga")
local CYRILLIC = Path("Fonts/ARIALN.TTF")	-- nombres de idioma: se ven igual en cualquier cliente
local LOGO_COORD = 70 / 128	-- el logo ocupa las 70 filas de arriba del TGA de 256x128

local C = {
	bg = { 0.055, 0.118, 0.165, 0.97 },
	panel = { 0.063, 0.16, 0.227, 1 },
	hover = { 0.1, 0.23, 0.32, 1 },
	field = { 0.03, 0.07, 0.1, 1 },
	line = { 1, 1, 1, 0.1 },
	accent = { 1, 0.416, 0.169, 1 },
	text = { 0.96, 0.965, 0.96, 1 },
	dim = { 0.6, 0.69, 0.75, 1 },
}

local W, H, PW = 500, 540, 460	-- ventana y ancho util de las paginas
local TAB_KEYS = { "tab_general", "tab_icon", "tab_messages" }
local LANGS = { { "auto" }, { "es", "Español" }, { "en", "English" }, { "ru", "Русский" }, { "pt", "Português" } }

local cfg, pages, tabButtons = nil, {}, {}
local refreshers = {}
local fontList, textList, langHooks = {}, {}, {}

---------------------------------------------------------------------------
-- Widgets
---------------------------------------------------------------------------

local function Skin(f, bg, border)
	f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
	f:SetBackdropColor(unpack(bg))
	f:SetBackdropBorderColor(unpack(border or C.line))
end

-- font: fuente fija; sin ella se usa la del idioma activo y se repone al cambiar de idioma.
local function Text(parent, size, color, justify, font)
	local fs = parent:CreateFontString(nil, "OVERLAY")
	if font then
		fs:SetFont(font, size, "")
	else
		fs:SetFont(ns.Font(), size, "")
		fontList[#fontList + 1] = { fs, size }
	end
	fs:SetTextColor(unpack(color or C.text))
	fs:SetJustifyH(justify or "LEFT")
	return fs
end

-- Texto traducible: se vuelve a escribir cuando cambia el idioma.
local function Loc(fs, key)
	textList[#textList + 1] = { fs, key }
	fs:SetText(ns.L[key])
	return fs
end

-- Cambia la clave de un texto ya registrado (sigue respondiendo al cambio de idioma).
local function SetLoc(fs, key)
	for _, e in ipairs(textList) do
		if e[1] == fs then e[2] = key break end
	end
	fs:SetText(ns.L[key])
end

local function Check(page, y, key, labelKey, descKey, opts)
	opts = opts or {}
	local b = CreateFrame("Button", nil, page)
	b:SetSize(PW, 40)
	b:SetPoint("TOPLEFT", 0, y)
	local box = CreateFrame("Frame", nil, b)
	box:SetSize(18, 18)
	box:SetPoint("TOPLEFT", 0, -2)
	Skin(box, C.field, C.line)
	local mark = box:CreateTexture(nil, "OVERLAY")
	mark:SetTexture(WHITE)
	mark:SetVertexColor(unpack(C.accent))
	mark:SetPoint("TOPLEFT", 3, -3)
	mark:SetPoint("BOTTOMRIGHT", -3, 3)
	local l = Text(b, 13)
	l:SetPoint("TOPLEFT", 28, -2)
	Loc(l, labelKey)
	local d = Text(b, 11, C.dim)
	d:SetPoint("TOPLEFT", 28, -20)
	Loc(d, descKey)
	b:SetScript("OnEnter", function() box:SetBackdropBorderColor(unpack(C.accent)) end)
	b:SetScript("OnLeave", function() box:SetBackdropBorderColor(unpack(C.line)) end)
	local function paint()
		local on = ns.db[key]
		if opts.inverse then on = not on end
		if on then mark:Show() else mark:Hide() end
	end
	b:SetScript("OnClick", function()
		ns.db[key] = not ns.db[key]
		paint()
		PlaySound("igMainMenuOptionCheckBoxOn")
		if opts.onChange then opts.onChange() end
	end)
	refreshers[#refreshers + 1] = paint
end

local function Slider(page, y, key, labelKey, min, max, step, suffixKey)
	local l = Text(page, 13)
	l:SetPoint("TOPLEFT", 0, y)
	Loc(l, labelKey)
	local v = Text(page, 13, C.accent, "RIGHT")
	v:SetPoint("TOPRIGHT", page, "TOPLEFT", PW, y)
	local s = CreateFrame("Slider", nil, page)
	s:SetOrientation("HORIZONTAL")
	s:SetSize(PW, 16)
	s:SetPoint("TOPLEFT", 0, y - 24)
	s:SetMinMaxValues(min, max)
	s:SetValueStep(step)
	local track = s:CreateTexture(nil, "BACKGROUND")
	track:SetTexture(WHITE)
	track:SetVertexColor(1, 1, 1, 0.12)
	track:SetHeight(4)
	track:SetPoint("LEFT")
	track:SetPoint("RIGHT")
	s:SetThumbTexture(WHITE)
	local thumb = s:GetThumbTexture()
	thumb:SetSize(10, 16)
	thumb:SetVertexColor(unpack(C.accent))
	s:SetScript("OnValueChanged", function(_, val)
		val = floor(val / step + 0.5) * step
		v:SetText(val .. ns.L[suffixKey])
		if ns.db[key] ~= val then
			ns.db[key] = val
			ns.ApplySettings()
		end
	end)
	refreshers[#refreshers + 1] = function()
		s:SetValue(ns.db[key])
		v:SetText(ns.db[key] .. ns.L[suffixKey])
	end
end

-- hint: texto fijo (p. ej. las variables) o, si hintKey, una clave traducible.
local function Edit(page, y, key, labelKey, hint, hintKey)
	local l = Text(page, 13)
	l:SetPoint("TOPLEFT", 0, y)
	Loc(l, labelKey)
	local h = Text(page, 11, C.dim, "RIGHT")
	h:SetPoint("TOPRIGHT", page, "TOPLEFT", PW, y - 1)
	if hintKey then Loc(h, hintKey) else h:SetText(hint or "") end
	local e = CreateFrame("EditBox", nil, page)
	e:SetSize(PW, 28)
	e:SetPoint("TOPLEFT", 0, y - 20)
	Skin(e, C.field, C.line)
	e:SetFontObject("GameFontHighlight")
	e:SetTextInsets(8, 8, 0, 0)
	e:SetAutoFocus(false)
	e:SetMaxLetters(200)
	-- vacio o igual al texto por defecto = seguir el idioma activo
	local function save(self)
		local t = self:GetText()
		if t == "" or t == ns.DefaultMsg(key) then ns.db[key] = "" else ns.db[key] = t end
	end
	e:SetScript("OnEditFocusGained", function(self) self:SetBackdropBorderColor(unpack(C.accent)) end)
	e:SetScript("OnEditFocusLost", function(self)
		self:SetBackdropBorderColor(unpack(C.line))
		save(self)
	end)
	e:SetScript("OnEnterPressed", function(self) save(self); self:ClearFocus() end)
	e:SetScript("OnEscapePressed", function(self) self:SetText(ns.Msg(key)); self:ClearFocus() end)
	refreshers[#refreshers + 1] = function() e:SetText(ns.Msg(key)); e:SetCursorPosition(0) end
end

local function Button(parent, textKey, w, primary, onClick)
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(w, 28)
	local base = primary and C.accent or C.panel
	local over = primary and { 1, 0.52, 0.3, 1 } or C.hover
	Skin(b, base, primary and C.accent or C.line)
	local t = Text(b, 12, primary and { 0.04, 0.1, 0.14, 1 } or C.text, "CENTER")
	t:SetPoint("CENTER")
	Loc(t, textKey)
	b:SetScript("OnEnter", function(self) self:SetBackdropColor(unpack(over)) end)
	b:SetScript("OnLeave", function(self) self:SetBackdropColor(unpack(base)) end)
	b:SetScript("OnClick", onClick)
	b.label = t
	return b
end

local function LanguageRow(page, y)
	local l = Text(page, 13)
	l:SetPoint("TOPLEFT", 0, y)
	Loc(l, "language")
	for i, def in ipairs(LANGS) do
		local code, name = def[1], def[2]
		local b = CreateFrame("Button", nil, page)
		b:SetSize(86, 26)
		b:SetPoint("TOPLEFT", (i - 1) * 93, y - 24)
		Skin(b, C.field, C.line)
		local t
		if name then
			t = Text(b, 12, C.text, "CENTER", CYRILLIC)
			t:SetText(name)
		else
			t = Text(b, 12, C.text, "CENTER")
			Loc(t, "lang_auto")
		end
		t:SetPoint("CENTER")
		local function paint()
			if ns.db.language == code then
				b:SetBackdropColor(unpack(C.panel))
				b:SetBackdropBorderColor(unpack(C.accent))
			else
				b:SetBackdropColor(unpack(C.field))
				b:SetBackdropBorderColor(unpack(C.line))
			end
		end
		b:SetScript("OnEnter", function(self) self:SetBackdropBorderColor(unpack(C.accent)) end)
		b:SetScript("OnLeave", paint)
		b:SetScript("OnClick", function()
			ns.db.language = code
			ns.SetLanguage(code)
		end)
		refreshers[#refreshers + 1] = paint
	end
end

---------------------------------------------------------------------------
-- Ventana
---------------------------------------------------------------------------

local function Refresh()
	for _, fn in ipairs(refreshers) do fn() end
end

function ns.ApplyLanguage()
	for _, e in ipairs(fontList) do e[1]:SetFont(ns.Font(), e[2], "") end
	for _, e in ipairs(textList) do e[1]:SetText(ns.L[e[2]]) end
	for _, fn in ipairs(langHooks) do fn() end
	if ns.db then
		if cfg then Refresh() end
		if ns.ApplySettings then ns.ApplySettings() end
	end
end

local function SelectTab(index)
	for i, page in ipairs(pages) do
		local t = tabButtons[i]
		if i == index then
			page:Show()
			t.label:SetTextColor(unpack(C.text))
			t.under:Show()
		else
			page:Hide()
			t.label:SetTextColor(unpack(C.dim))
			t.under:Hide()
		end
	end
end

local function BuildGeneral(p)
	Check(p, 0, "enabled", "enabled", "enabled_d")
	Check(p, -52, "raid", "raid", "raid_d")
	Check(p, -104, "whisper", "whisper", "whisper_d")
	Check(p, -156, "whisperSkipAddon", "skipaddon", "skipaddon_d")
	Check(p, -208, "showMinimap", "minimap", "minimap_d", { onChange = function() ns.UpdateMinimap() end })
	LanguageRow(p, -264)
end

local function BuildIcon(p)
	Check(p, 0, "showIcon", "showicon", "showicon_d")
	Check(p, -52, "sound", "sound", "sound_d")
	Slider(p, -118, "iconSize", "size", 32, 128, 4, "suf_px")
	Slider(p, -184, "duration", "seconds", 5, 30, 1, "suf_s")
	-- Para mover el icono: "Probar alerta" y arrastrarlo. Esto lo devuelve al centro.
	Button(p, "btn_resetpos", 150, false, function() ns.ResetPosition() end):SetPoint("TOPLEFT", 0, -256)
end

local function BuildMessages(p)
	Edit(p, 0, "raidMsg", "lbl_raid", "{player} {spell} {caller}")
	Edit(p, -66, "whisperMsg", "lbl_whisper", "{player} {spell} {caller}")
	Edit(p, -132, "urgentText", "lbl_urgent", nil, "hint_urgent")
	local info = Text(p, 11, C.dim)
	info:SetWidth(PW)
	info:SetPoint("TOPLEFT", 0, -204)
	Loc(info, "vars_info")
end

local function Build()
	cfg = CreateFrame("Frame", "RaidCDCallConfig", UIParent)
	cfg:SetSize(W, H)
	cfg:SetPoint("CENTER")
	cfg:SetFrameStrata("DIALOG")
	Skin(cfg, C.bg, { 1, 1, 1, 0.15 })
	cfg:SetMovable(true)
	cfg:EnableMouse(true)
	cfg:SetClampedToScreen(true)
	cfg:Hide()
	tinsert(UISpecialFrames, "RaidCDCallConfig")
	if VornBrand and VornBrand.RaidCDCall then VornBrand.RaidCDCall.Attach(cfg) end

	-- Cabecera (arrastrable)
	local head = CreateFrame("Frame", nil, cfg)
	head:SetPoint("TOPLEFT", 1, -1)
	head:SetPoint("TOPRIGHT", -1, -1)
	head:SetHeight(56)
	head:EnableMouse(true)
	head:RegisterForDrag("LeftButton")
	head:SetScript("OnDragStart", function() cfg:StartMoving() end)
	head:SetScript("OnDragStop", function() cfg:StopMovingOrSizing() end)
	local hb = head:CreateTexture(nil, "BACKGROUND")
	hb:SetAllPoints()
	hb:SetTexture(WHITE)
	hb:SetVertexColor(unpack(C.panel))
	local stripe = head:CreateTexture(nil, "ARTWORK")
	stripe:SetTexture(WHITE)
	stripe:SetVertexColor(unpack(C.accent))
	stripe:SetHeight(2)
	stripe:SetPoint("BOTTOMLEFT")
	stripe:SetPoint("BOTTOMRIGHT")

	local logo = head:CreateTexture(nil, "OVERLAY")
	logo:SetTexture(LOGO)
	logo:SetTexCoord(0, 1, 0, LOGO_COORD)
	logo:SetSize(130, 36)
	logo:SetPoint("LEFT", 16, 0)
	local title = Text(head, 17)
	title:SetPoint("LEFT", logo, "RIGHT", 22, 5)
	title:SetText("RaidCDCall")
	local sub = Text(head, 11, C.dim)
	sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
	sub:SetText("v" .. (GetAddOnMetadata(ADDON, "Version") or "?") .. "  ·  Vörn Technologies")

	local close = CreateFrame("Button", nil, head)
	close:SetSize(26, 26)
	close:SetPoint("RIGHT", -12, 0)
	local cx = Text(close, 18, C.dim, "CENTER")
	cx:SetPoint("CENTER", 0, 1)
	cx:SetText("x")
	close:SetScript("OnEnter", function() cx:SetTextColor(unpack(C.accent)) end)
	close:SetScript("OnLeave", function() cx:SetTextColor(unpack(C.dim)) end)
	close:SetScript("OnClick", function() cfg:Hide() end)

	-- Pestañas
	local tabs = CreateFrame("Frame", nil, cfg)
	tabs:SetPoint("TOPLEFT", 1, -57)
	tabs:SetPoint("TOPRIGHT", -1, -57)
	tabs:SetHeight(34)
	local tline = tabs:CreateTexture(nil, "BACKGROUND")
	tline:SetTexture(WHITE)
	tline:SetVertexColor(unpack(C.line))
	tline:SetHeight(1)
	tline:SetPoint("BOTTOMLEFT")
	tline:SetPoint("BOTTOMRIGHT")
	for i, key in ipairs(TAB_KEYS) do
		local t = CreateFrame("Button", nil, tabs)
		t:SetSize(110, 34)
		t:SetPoint("TOPLEFT", 14 + (i - 1) * 112, 0)
		t.label = Text(t, 13, C.dim, "CENTER")
		t.label:SetPoint("CENTER", 0, 1)
		Loc(t.label, key)
		t.under = t:CreateTexture(nil, "OVERLAY")
		t.under:SetTexture(WHITE)
		t.under:SetVertexColor(unpack(C.accent))
		t.under:SetHeight(2)
		t.under:SetPoint("BOTTOMLEFT", 8, 0)
		t.under:SetPoint("BOTTOMRIGHT", -8, 0)
		t.under:Hide()
		t:SetScript("OnEnter", function(self) self.label:SetTextColor(unpack(C.text)) end)
		t:SetScript("OnLeave", function(self)
			if not self.under:IsShown() then self.label:SetTextColor(unpack(C.dim)) end
		end)
		t:SetScript("OnClick", function() SelectTab(i) end)
		tabButtons[i] = t

		local page = CreateFrame("Frame", nil, cfg)
		page:SetSize(PW, 340)
		page:SetPoint("TOPLEFT", 20, -110)
		page:Hide()
		pages[i] = page
	end
	BuildGeneral(pages[1])
	BuildIcon(pages[2])
	BuildMessages(pages[3])

	-- Pie
	local fline = cfg:CreateTexture(nil, "BACKGROUND")
	fline:SetTexture(WHITE)
	fline:SetVertexColor(unpack(C.line))
	fline:SetHeight(1)
	fline:SetPoint("BOTTOMLEFT", 1, 58)
	fline:SetPoint("BOTTOMRIGHT", -1, 58)
	-- Probar alerta <-> Quitar prueba (vuelve solo cuando la prueba termina a los 10 s).
	local testBtn = Button(cfg, "btn_test", 130, true, function() ns.ToggleTest() end)
	testBtn:SetPoint("BOTTOMLEFT", 20, 16)
	ns.OnTestChanged = function(testing)
		SetLoc(testBtn.label, testing and "btn_untest" or "btn_test")
	end
	ns.OnTestChanged(ns.IsTesting())
	Button(cfg, "btn_resetall", 130, false, function()
		SlashCmdList.RAIDCDCALL("reset")
		Refresh()
	end):SetPoint("BOTTOMLEFT", 160, 16)

	SelectTab(1)
end

function ns.ToggleConfig()
	if not cfg then Build() end
	if cfg:IsShown() then
		cfg:Hide()
	else
		Refresh()
		cfg:Show()
	end
end

-- Si la ventana esta abierta, repinta los controles (p. ej. tras cambiar el bloqueo desde el minimapa).
function ns.RefreshConfig()
	if cfg and cfg:IsShown() then Refresh() end
end

---------------------------------------------------------------------------
-- Boton del minimapa
---------------------------------------------------------------------------

local mm

local function PlaceMinimapButton()
	local a = math.rad(ns.db.minimapAngle)
	local r = Minimap:GetWidth() / 2 + 5
	mm:ClearAllPoints()
	mm:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * r, math.sin(a) * r)
end

local function DragMinimapButton()
	local mx, my = Minimap:GetCenter()
	local px, py = GetCursorPosition()
	local s = Minimap:GetEffectiveScale()
	ns.db.minimapAngle = math.deg(atan2(py / s - my, px / s - mx)) % 360
	PlaceMinimapButton()
end

local function BuildMinimapButton()
	mm = CreateFrame("Button", "RaidCDCallMinimapButton", Minimap)
	mm:SetSize(31, 31)
	mm:SetFrameStrata("MEDIUM")
	mm:SetFrameLevel(8)
	mm:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	mm:RegisterForDrag("LeftButton")
	mm:SetHighlightTexture(Path("Interface/Minimap/UI-Minimap-ZoomButton-Highlight"))

	local bg = mm:CreateTexture(nil, "BACKGROUND")
	bg:SetSize(20, 20)
	bg:SetPoint("TOPLEFT", 7, -5)
	bg:SetTexture(Path("Interface/Minimap/UI-Minimap-Background"))
	bg:SetVertexColor(0.063, 0.16, 0.227)
	-- escudo del logo (parte izquierda del TGA)
	local icon = mm:CreateTexture(nil, "ARTWORK")
	icon:SetSize(14, 17)
	icon:SetPoint("CENTER", bg, "CENTER")
	icon:SetTexture(LOGO)
	icon:SetTexCoord(0, 0.195, 0.098, 0.547)
	local ring = mm:CreateTexture(nil, "OVERLAY")
	ring:SetSize(53, 53)
	ring:SetTexture(Path("Interface/Minimap/MiniMap-TrackingBorder"))
	ring:SetPoint("TOPLEFT")

	mm:SetScript("OnClick", function(_, button)
		if button == "RightButton" then
			ns.ToggleTest()
		else
			ns.ToggleConfig()
		end
	end)
	mm:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", DragMinimapButton) end)
	mm:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	mm:SetScript("OnEnter", function(self)
		local L = ns.L
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine("RaidCDCall", 1, 0.416, 0.169)
		GameTooltip:AddLine(L.mm_left, 1, 1, 1)
		GameTooltip:AddLine(L.mm_right, 1, 1, 1)
		GameTooltip:AddLine(L.mm_drag, 0.6, 0.69, 0.75)
		GameTooltip:Show()
	end)
	mm:SetScript("OnLeave", GameTooltip_Hide)
end

function ns.UpdateMinimap()
	if not ns.db then return end
	if not mm then
		if not ns.db.showMinimap then return end
		BuildMinimapButton()
	end
	if ns.db.showMinimap then
		PlaceMinimapButton()
		mm:Show()
	else
		mm:Hide()
	end
end

---------------------------------------------------------------------------
-- Entrada en Interfaz > AddOns
---------------------------------------------------------------------------

local panel = CreateFrame("Frame", "RaidCDCallPanel")
panel.name = "RaidCDCall"
local pb = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
pb:SetPoint("TOPLEFT", 16, -16)
pb:SetSize(180, 24)
pb:SetText(ns.L.btn_open)
langHooks[#langHooks + 1] = function() pb:SetText(ns.L.btn_open) end
pb:SetScript("OnClick", function()
	HideUIPanel(InterfaceOptionsFrame)
	HideUIPanel(GameMenuFrame)
	if not (cfg and cfg:IsShown()) then ns.ToggleConfig() end
end)
if VornBrand and VornBrand.RaidCDCall then VornBrand.RaidCDCall.Panel(panel) end
InterfaceOptions_AddCategory(panel)
