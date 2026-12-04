-- Icono de alerta: aparece cuando alguien te pide un defensivo desde ExRT y se
-- desvanece al lanzar ese hechizo (o al acabar el tiempo).
-- No necesita ExRT: solo quien pide el defensivo lo usa; para recibir basta este addon.
-- Para moverlo: "Probar alerta" y arrastrar el icono de prueba; la posicion se guarda.
local ADDON, ns = ...

-- MAX: alertas a la vez; si llega otra, se quita la mas antigua.
-- GAP: hueco minimo entre dos alertas (del texto de una al icono de la siguiente).
local MAX, GAP, FADE = 3, 20, 0.6
local TEST_TIME = 10	-- segundos que dura la alerta de prueba
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"
local active, pool = {}, {}
local anchor
local TestChanged	-- se define mas abajo; declarada aqui para usarla en Release

-- Alto del texto de debajo del icono (aviso + hechizo + quien lo pide [+ arrastra]).
local function TextHeight(a)
	local function h(fs, def)
		local v = fs:GetStringHeight()
		return (v and v > 0) and v or def
	end
	local total = 8 + h(a.urgent, 22) + 4 + h(a.title, 16) + 2 + h(a.sub, 13)
	if a.test then total = total + 4 + h(a.hint, 12) end
	return total
end

-- En columna hacia abajo desde el ancla: cada alerta deja sitio a su texto.
local function Layout()
	local size, y = ns.db.iconSize, 0
	for _, a in ipairs(active) do
		a:ClearAllPoints()
		a:SetPoint("CENTER", anchor, "CENTER", 0, y)
		y = y - (size + TextHeight(a) + GAP)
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
	local wasTest = a.test
	a.test = false
	Layout()
	if wasTest then TestChanged() end
end

-- Hay prueba en pantalla (alerta de prueba que aun no se esta desvaneciendo).
function ns.IsTesting()
	for _, a in ipairs(active) do
		if a.test and not a.fading then return true end
	end
	return false
end

-- Mientras hay prueba el icono se puede arrastrar; el boton de la configuracion cambia de texto.
TestChanged = function()
	local testing = ns.IsTesting()
	if anchor then
		anchor:EnableMouse(testing)
		-- Si la prueba acaba mientras lo arrastras, se suelta y se guarda donde quedo.
		if not testing and anchor.moving then anchor:GetScript("OnDragStop")(anchor) end
	end
	if ns.OnTestChanged then ns.OnTestChanged(testing) end
end

local function StartFade(a)
	a.fading, a.fade = true, FADE
	pcall(ActionButton_HideOverlayGlow, a)
	if a.test then TestChanged() end
end

local function OnUpdate(a, el)
	a.age = a.age + el
	if a.fading then
		a.fade = a.fade - el
		if a.fade <= 0 then return Release(a) end
		a:SetAlpha(a.fade / FADE)
		return
	end
	-- La prueba no corre mientras la arrastras.
	if not (a.test and anchor.moving) then a.left = a.left - el end
	-- El alto del texto puede no estar listo en el primer fotograma: se recoloca un momento.
	if a.age < 0.5 then Layout() end
	a.urgent:SetAlpha(0.7 + 0.3 * math.sin(a.age * 9))
	-- Efecto de entrada con el tamano (no con SetScale, que desplaza la posicion).
	local k = a.age < 0.2 and (1.5 - 2.5 * a.age) or 1
	if k ~= a.k then
		a.k = k
		a:SetSize(ns.db.iconSize * k, ns.db.iconSize * k)
	end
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
	-- Segunda linea solo en la prueba: "Arrastra para moverlo".
	a.hint = a:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	a.hint:SetTextColor(1, 0.82, 0)
	a.hint:SetPoint("TOP", a.sub, "BOTTOM", 0, -4)
	return a
end

-- idsCsv: "id1,id2,..." (el primero es el principal). caller: quien lo pide.
-- isTest: alerta de prueba (dura TEST_TIME, se puede arrastrar y quitar con ns.ClearTest).
function ns.ShowAlert(idsCsv, caller, isTest)
	local db = ns.db
	if not db.showIcon and not isTest then return end
	local ids, main = {}, nil
	for digits in tostring(idsCsv):gmatch("%d+") do
		local n = tonumber(digits)
		ids[n] = true
		main = main or n
	end
	if not main then return end
	-- Icono: el del hechizo principal o, si el cliente no lo conoce, el de alguna variante.
	local name, _, tex = GetSpellInfo(main)
	if not tex then
		for digits in tostring(idsCsv):gmatch("%d+") do
			local n, _, t = GetSpellInfo(tonumber(digits))
			if t then name, tex = name or n, t break end
		end
	end
	if not tex and name then tex = select(3, GetSpellInfo(name)) end
	tex = tex or QUESTION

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
	a.test = isTest and true or false
	a.left, a.age, a.fading, a.k = isTest and TEST_TIME or db.duration, 0, false, 1
	a:SetScale(1)
	a:SetSize(db.iconSize, db.iconSize)
	a.icon:SetTexture(tex)
	a.urgent:SetFont(ns.Font(), 22, "OUTLINE")
	a.urgent:SetText(ns.Msg("urgentText"))
	a.title:SetText(name or "?")
	a.sub:SetFont(ns.Font(), 13, "")
	a.sub:SetText(ns.L.alert_asks:format(caller or "?"))
	a.hint:SetFont(ns.Font(), 12, "OUTLINE")
	a.hint:SetText(ns.L.preview_label)
	if a.test then a.hint:Show() else a.hint:Hide() end
	a:SetAlpha(1)
	a:Show()
	a:SetScript("OnUpdate", OnUpdate)
	pcall(ActionButton_ShowOverlayGlow, a)
	Layout()
	if db.sound then PlaySound("RaidWarning") end
	TestChanged()	-- tambien si una alerta real reemplaza a la de prueba
end

-- Prueba: una sola alerta. TestAlert(n) muestra n (hasta 3) para revisar la separacion.
local TEST_IDS = { "31821", "6940", "98008" }	-- Aura de devocion, Mano de sacrificio, Totem de enlace de espiritu
function ns.TestAlert(n)
	local me = UnitName("player")
	n = math.max(1, math.min(tonumber(n) or 1, #TEST_IDS))
	for i = 1, n do ns.ShowAlert(TEST_IDS[i], me, true) end
end

-- Quita al momento las alertas de prueba (las de verdad se quedan).
function ns.ClearTest()
	local list = {}
	for _, a in ipairs(active) do
		if a.test then list[#list + 1] = a end
	end
	for _, a in ipairs(list) do Release(a) end
end

-- Probar alerta <-> Quitar prueba.
function ns.ToggleTest()
	if ns.IsTesting() then ns.ClearTest() else ns.TestAlert() end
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
	anchor:SetPoint(db.point or "CENTER", UIParent, db.relPoint or "CENTER", db.x or 0, db.y or 0)
	for _, a in ipairs(active) do
		a:SetSize(db.iconSize, db.iconSize)
		a.hint:SetFont(ns.Font(), 12, "OUTLINE")
		a.hint:SetText(ns.L.preview_label)
	end
	Layout()
	if ns.UpdateMinimap then ns.UpdateMinimap() end
end

-- Vuelve a poner el icono en el centro de la pantalla.
function ns.ResetPosition()
	local db = ns.db
	db.point, db.relPoint, db.x, db.y = nil, nil, nil, nil
	ns.ApplySettings()
end

function ns.InitAlerts()
	-- Ancla invisible del tamano del icono; solo se puede agarrar durante la prueba.
	anchor = CreateFrame("Frame", "RaidCDCallAnchor", UIParent)
	anchor:SetFrameStrata("HIGH")
	anchor:SetMovable(true)
	anchor:SetClampedToScreen(true)
	anchor:EnableMouse(false)
	anchor:RegisterForDrag("LeftButton")
	anchor:SetScript("OnDragStart", function(self)
		if ns.IsTesting() then
			self.moving = true
			self:StartMoving()
		end
	end)
	anchor:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		self.moving = false
		SavePosition()
	end)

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
