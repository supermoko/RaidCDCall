-- Icono de alerta: aparece cuando alguien te pide un defensivo desde ExRT y se
-- desvanece al lanzar ese hechizo (o al acabar el tiempo).
local ADDON, ns = ...

local MAX, GAP, FADE = 6, 10, 0.6
local active, pool = {}, {}
local anchor

local function Layout()
	local size = ns.db.iconSize
	for i, a in ipairs(active) do
		a:ClearAllPoints()
		a:SetPoint("TOPLEFT", anchor, "TOPLEFT", (i - 1) * (size + GAP), 0)
	end
end

local function Release(a)
	pcall(ActionButton_HideOverlayGlow, a)
	a:Hide()
	a:SetScript("OnUpdate", nil)
	for i, v in ipairs(active) do
		if v == a then table.remove(active, i) break end
	end
	pool[#pool + 1] = a
	Layout()
end

local function StartFade(a)
	a.fading, a.fade = true, FADE
	pcall(ActionButton_HideOverlayGlow, a)
end

local function OnUpdate(a, el)
	a.age = a.age + el
	if a.fading then
		a.fade = a.fade - el
		if a.fade <= 0 then return Release(a) end
		a:SetAlpha(a.fade / FADE)
		return
	end
	a.left = a.left - el
	a.urgent:SetAlpha(0.7 + 0.3 * math.sin(a.age * 9))
	a:SetScale(a.age < 0.2 and (1.5 - 2.5 * a.age) or 1)
	if a.left <= 0 then StartFade(a) end
end

local function Acquire()
	local a = table.remove(pool)
	if a then return a end
	a = CreateFrame("Frame", nil, UIParent)
	a:SetFrameStrata("HIGH")
	a.border = a:CreateTexture(nil, "BACKGROUND")
	a.border:SetPoint("TOPLEFT", -2, 2)
	a.border:SetPoint("BOTTOMRIGHT", 2, -2)
	a.border:SetTexture(0, 0, 0, 1)
	a.icon = a:CreateTexture(nil, "ARTWORK")
	a.icon:SetAllPoints()
	a.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	a.urgent = a:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	a.urgent:SetFont(STANDARD_TEXT_FONT, 22, "OUTLINE")
	a.urgent:SetTextColor(1, 0.416, 0.169)
	a.urgent:SetPoint("TOP", a, "BOTTOM", 0, -8)
	a.title = a:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	a.title:SetPoint("TOP", a.urgent, "BOTTOM", 0, -4)
	a.sub = a:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	a.sub:SetPoint("TOP", a.title, "BOTTOM", 0, -2)
	return a
end

-- idsCsv: "id1,id2,..." (el primero es el principal). caller: quien lo pide.
function ns.ShowAlert(idsCsv, caller)
	local db = ns.db
	if not db.showIcon then return end
	local ids, main = {}, nil
	for digits in tostring(idsCsv):gmatch("%d+") do
		local n = tonumber(digits)
		ids[n] = true
		main = main or n
	end
	if not main then return end
	local name, _, tex = GetSpellInfo(main)
	tex = tex or "Interface\\Icons\\INV_Misc_QuestionMark"

	local a
	for _, v in ipairs(active) do
		if v.main == main then a = v break end
	end
	if not a then
		if #active >= MAX then Release(active[1]) end
		a = Acquire()
		active[#active + 1] = a
	end

	a.main, a.ids, a.name = main, ids, name
	a.left, a.age, a.fading = db.duration, 0, false
	a:SetSize(db.iconSize, db.iconSize)
	a.icon:SetTexture(tex)
	a.urgent:SetFont(ns.Font(), 22, "OUTLINE")
	a.urgent:SetText(ns.Msg("urgentText"))
	a.title:SetText(name or "?")
	a.sub:SetFont(ns.Font(), 13, "")
	a.sub:SetText(ns.L.alert_asks:format(caller or "?"))
	a:SetAlpha(1)
	a:Show()
	a:SetScript("OnUpdate", OnUpdate)
	pcall(ActionButton_ShowOverlayGlow, a)
	Layout()
	if db.sound then PlaySound("RaidWarning") end
end

function ns.TestAlert()
	local me = UnitName("player")
	ns.ShowAlert("31821", me)	-- Aura de devocion
	ns.ShowAlert("6940", me)	-- Mano de sacrificio
end

local function SavePosition()
	local point, _, relPoint, x, y = anchor:GetPoint()
	local db = ns.db
	db.point, db.relPoint, db.x, db.y = point, relPoint, x, y
end

function ns.ApplySettings()
	local db = ns.db
	if not anchor then return end
	anchor:SetSize(db.iconSize, db.iconSize)
	anchor:ClearAllPoints()
	anchor:SetPoint(db.point or "CENTER", UIParent, db.relPoint or "CENTER", db.x or 0, db.y or 150)
	anchor:EnableMouse(not db.locked)
	if db.locked then anchor.preview:Hide() else anchor.preview:Show() end
	anchor.preview.label:SetFont(ns.Font(), 13, "OUTLINE")
	anchor.preview.label:SetText(ns.L.preview_label)
	for _, a in ipairs(active) do a:SetSize(db.iconSize, db.iconSize) end
	Layout()
	if ns.UpdateMinimap then ns.UpdateMinimap() end
end

function ns.SetLocked(locked)
	ns.db.locked = locked and true or false
	ns.ApplySettings()
end

function ns.InitAlerts()
	anchor = CreateFrame("Frame", "RaidCDCallAnchor", UIParent)
	anchor:SetMovable(true)
	anchor:SetClampedToScreen(true)
	anchor:RegisterForDrag("LeftButton")
	anchor:SetScript("OnDragStart", function(self)
		if not ns.db.locked then self:StartMoving() end
	end)
	anchor:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		SavePosition()
	end)

	-- Vista previa visible solo con el icono desbloqueado.
	local p = CreateFrame("Frame", nil, anchor)
	p:SetAllPoints()
	p.icon = p:CreateTexture(nil, "ARTWORK")
	p.icon:SetAllPoints()
	p.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
	p.icon:SetTexture(select(3, GetSpellInfo(31821)) or "Interface\\Icons\\INV_Misc_QuestionMark")
	p.icon:SetAlpha(0.7)
	p.label = p:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	p.label:SetPoint("TOP", p, "BOTTOM", 0, -4)
	p:Hide()
	anchor.preview = p

	local ev = CreateFrame("Frame")
	ev:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
	ev:SetScript("OnEvent", function(_, _, unit, spell, _, _, spellID)
		if unit ~= "player" then return end
		for _, a in ipairs(active) do
			if not a.fading and (a.ids[spellID] or a.name == spell) then StartFade(a) end
		end
	end)

	ns.ApplySettings()
end
