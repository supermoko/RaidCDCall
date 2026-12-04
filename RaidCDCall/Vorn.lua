-- Marca Vörn Technologies: logo bajo la ventana principal y crédito en Interfaz > AddOns.
local ADDON = ...
local BS = string.char(92)
local function Path(s) return (s:gsub("/", BS)) end
local LOGO = Path("Interface/AddOns/" .. ADDON .. "/Media/vorn-logo.tga")
local W, H, COORD = 180, 49, 0.546875

-- Segun el idioma del cliente (la fuente de Blizzard solo trae cirilico en ruRU).
local TEXTS = {
	esES = { "Ingeniería que protege tu negocio.", "Desarrollado por" },
	enUS = { "Engineering that protects your business.", "Developed by" },
	ruRU = { "Инженерия, которая защищает ваш бизнес.", "Разработано" },
	ptBR = { "Engenharia que protege o seu negócio.", "Desenvolvido por" },
}
TEXTS.esMX, TEXTS.enGB, TEXTS.ptPT = TEXTS.esES, TEXTS.enUS, TEXTS.ptBR
local T = TEXTS[GetLocale()] or TEXTS.enUS
local TAGLINE, BY = T[1], T[2]

VornBrand = VornBrand or {}
local B = {}
VornBrand[ADDON] = B

local function Tip(self)
	GameTooltip:SetOwner(self, "ANCHOR_TOP")
	GameTooltip:AddLine("Vörn Technologies", 1, 0.42, 0.17)
	GameTooltip:AddLine(TAGLINE, 1, 1, 1, true)
	GameTooltip:Show()
end

local function Badge(parent, scale)
	local f = CreateFrame("Frame", nil, parent)
	f:SetSize((W + 20) * scale, (H + 14) * scale)
	f:SetBackdrop({
		bgFile = Path("Interface/Tooltips/UI-Tooltip-Background"),
		edgeFile = Path("Interface/Tooltips/UI-Tooltip-Border"),
		tile = true, tileSize = 16, edgeSize = 12,
		insets = { left = 3, right = 3, top = 3, bottom = 3 },
	})
	f:SetBackdropColor(0.063, 0.16, 0.227, 0.92)
	f:SetBackdropBorderColor(1, 0.416, 0.169, 0.8)
	local t = f:CreateTexture(nil, "ARTWORK")
	t:SetTexture(LOGO)
	t:SetTexCoord(0, 1, 0, COORD)
	t:SetSize(W * scale, H * scale)
	t:SetPoint("CENTER")
	f:EnableMouse(true)
	f:SetScript("OnEnter", Tip)
	f:SetScript("OnLeave", GameTooltip_Hide)
	return f
end

-- Insignia centrada bajo una ventana.
function B.Attach(frame)
	if frame.vornBadge then return end
	local f = Badge(frame, 1)
	f:SetPoint("TOP", frame, "BOTTOM", 0, -4)
	frame.vornBadge = f
end

-- Crédito dentro de un panel de Interfaz > AddOns.
function B.Panel(panel)
	if panel.vornBadge then return end
	local f = Badge(panel, 1.3)
	f:SetPoint("BOTTOMLEFT", 16, 16)
	local by = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	by:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 2, 8)
	by:SetText(BY .. " |cffff6a2bVörn Technologies|r")
	local tag = panel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	tag:SetPoint("BOTTOMLEFT", by, "TOPLEFT", 0, 4)
	tag:SetText(TAGLINE)
	panel.vornBadge = f
end
