-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: The Modern marker style: item level rings and durability bars (enchant/gem icons to come)

local addonName, ns = ...

ns.renderers = ns.renderers or {}

-- Ring size and the width of its colored edge, in pixels at UI scale 1.
local RING_SIZE  = 26
local RING_EDGE  = 2
local RING_FONT  = 10

-- Blizzard's round mask, used with these wrap modes on round icons in the
-- PvP UI and the reward track (PVPUITemplates.xml, RewardTrackTemplates.xml).
local CIRCLE_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local MASK_WRAP   = "CLAMPTOBLACKADDITIVE"

-- Edge colors: below, near, and above the average item level, and the
-- neutral color used when item level coloring is off.
local COLORS = {
	low   = { 1.000, 0.290, 0.290 }, -- #ff4a4a
	mid   = { 1.000, 0.820, 0.000 }, -- #ffd100
	high  = { 0.243, 0.878, 0.243 }, -- #3ee03e
	plain = { 0.600, 0.600, 0.600 },
}

-- The ring's dark center, matching the character pane's slot backgrounds.
local CENTER_COLOR = { 0.07, 0.055, 0.04 }

-- Durability bar: its thickness and gap from the slot button, in pixels at
-- UI scale 1, and its border and empty colors. It runs along the button's
-- inner edge, as long as the button, between the button and the ring.
local BAR_THICKNESS = 4
local BAR_GAP       = 3
local BAR_BORDER    = 1
local BAR_EDGE_COLOR  = { 0.290, 0.251, 0.212 } -- #4a4036
local BAR_EMPTY_COLOR = { 0.047, 0.039, 0.031 } -- #0c0a08

-- Where the ring sits relative to its slot button, by side of the pane:
-- the ring's point, the button's point, then x and y offsets. The gap
-- between ring and button leaves room for 8d's durability bar.
local anchors = {
	left   = { "LEFT",   "RIGHT", 10,  0 },
	right  = { "RIGHT",  "LEFT", -10,  0 },
	bottom = { "BOTTOM", "TOP",    0, 10 },
}

-- The markers already created on a pane, by kind and slot name, reused on
-- every redraw, kept under this style's own key like Legacy's.
local function markers(pane)
	if not pane.modern then
		pane.modern = { ilvl = {}, dura = {} }
	end
	return pane.modern
end

-- A texture of the ring, inset from its edges, cut to a circle.
local function makeCircle(ring, sublevel, inset)
	local tex = ring:CreateTexture(nil, "ARTWORK", nil, sublevel)
	tex:SetPoint("TOPLEFT", inset, -inset)
	tex:SetPoint("BOTTOMRIGHT", -inset, inset)
	local mask = ring:CreateMaskTexture()
	mask:SetTexture(CIRCLE_MASK, MASK_WRAP, MASK_WRAP)
	mask:SetAllPoints(tex)
	tex:AddMaskTexture(mask)
	return tex
end

local function makeRing(button, side)
	local ring = CreateFrame("Frame", nil, button)
	ring:SetSize(RING_SIZE, RING_SIZE)
	local a = anchors[side]
	ring:SetPoint(a[1], button, a[2], a[3], a[4])

	-- A full colored disc with a dark disc on top, smaller by the edge
	-- width, leaves a colored ring.
	ring.edge = makeCircle(ring, 0, 0)
	ring.center = makeCircle(ring, 1, RING_EDGE)
	ring.center:SetColorTexture(unpack(CENTER_COLOR))

	-- The number fills the whole ring and is centered inside it, so 1, 2
	-- and 3 digit numbers all sit in the middle. Word wrap is off so a wide
	-- number never breaks onto a second line.
	ring.text = ring:CreateFontString(nil, "OVERLAY")
	ring.text:SetFont("Fonts\\FRIZQT__.TTF", RING_FONT, "OUTLINE")
	ring.text:SetAllPoints(ring)
	ring.text:SetJustifyH("CENTER")
	ring.text:SetJustifyV("MIDDLE")
	ring.text:SetWordWrap(false)
	ring.text:SetTextColor(1, 1, 1)
	return ring
end

-- The edge color for an item level, against avgIlvl (see fetchAverageIlvl),
-- with the same 10 level thresholds as Legacy.
local function ringColor(iLevel, avgIlvl)
	if not ns.db.color then
		return COLORS.plain
	elseif iLevel <= avgIlvl - 10 then
		return COLORS.low
	elseif iLevel >= avgIlvl + 10 then
		return COLORS.high
	end
	return COLORS.mid
end

-- Creates a slot's durability bar: a frame along the button's inner edge
-- with a colored border, a dark empty area, and a fill that grows from the
-- bottom (or from the left on the weapons, whose bar lies flat above them).
local function makeBar(button, side)
	local bar = CreateFrame("Frame", nil, button)

	-- Sizes rounded to whole screen pixels at the pane's scale. Otherwise a
	-- 4 unit bar can cover, say, 3.4 pixels, and the game rounds its edges
	-- differently depending on where it lands, so bars on one side of the
	-- pane look thinner than on the other. The border keeps at least one
	-- pixel and the bar at least three, so neither disappears at small UI
	-- scales.
	local scale = button:GetEffectiveScale()
	local thickness = PixelUtil.GetNearestPixelSize(BAR_THICKNESS, scale, 3)
	local gap = PixelUtil.GetNearestPixelSize(BAR_GAP, scale, 1)
	local border = PixelUtil.GetNearestPixelSize(BAR_BORDER, scale, 1)
	if side == "left" then
		bar:SetPoint("TOPLEFT", button, "TOPRIGHT", gap, 0)
		bar:SetPoint("BOTTOMLEFT", button, "BOTTOMRIGHT", gap, 0)
		bar:SetWidth(thickness)
	elseif side == "right" then
		bar:SetPoint("TOPRIGHT", button, "TOPLEFT", -gap, 0)
		bar:SetPoint("BOTTOMRIGHT", button, "BOTTOMLEFT", -gap, 0)
		bar:SetWidth(thickness)
	else
		bar:SetPoint("BOTTOMLEFT", button, "TOPLEFT", 0, gap)
		bar:SetPoint("BOTTOMRIGHT", button, "TOPRIGHT", 0, gap)
		bar:SetHeight(thickness)
	end
	bar.vertical = side ~= "bottom"

	-- The fill's full length: the button's side, less the border at each end.
	if bar.vertical then
		bar.length = button:GetHeight() - 2 * border
	else
		bar.length = button:GetWidth() - 2 * border
	end

	local edge = bar:CreateTexture(nil, "BACKGROUND")
	edge:SetAllPoints(bar)
	edge:SetColorTexture(unpack(BAR_EDGE_COLOR))

	local empty = bar:CreateTexture(nil, "BORDER")
	empty:SetPoint("TOPLEFT", border, -border)
	empty:SetPoint("BOTTOMRIGHT", -border, border)
	empty:SetColorTexture(unpack(BAR_EMPTY_COLOR))

	bar.fill = bar:CreateTexture(nil, "ARTWORK")
	if bar.vertical then
		bar.fill:SetPoint("BOTTOMLEFT", border, border)
		bar.fill:SetPoint("BOTTOMRIGHT", -border, border)
	else
		bar.fill:SetPoint("TOPLEFT", border, -border)
		bar.fill:SetPoint("BOTTOMLEFT", border, border)
	end
	return bar
end

-- Draws or updates a slot's durability bar. Items without durability
-- (neck, rings, trinkets) get no bar. Above 25% the fill is green, from 1%
-- to 25% yellow; a broken item shows a full red bar, so it can't be read
-- as having no bar at all. The durability setting hides the bars.
local function drawBar(pane, button, slot)
	local bars = markers(pane).dura
	local current, maximum = ns.fetchDura(slot.name)
	if not current or current == -1 then
		if bars[slot.name] then
			bars[slot.name]:Hide()
		end
		return
	end

	local bar = bars[slot.name]
	if not bar then
		bar = makeBar(button, slot.side)
		bars[slot.name] = bar
	end

	local share, color
	if current == 0 then
		share, color = 1, COLORS.low
	elseif current / maximum > 0.25 then
		share, color = current / maximum, COLORS.high
	else
		share, color = current / maximum, COLORS.mid
	end
	if bar.vertical then
		bar.fill:SetHeight(bar.length * share)
	else
		bar.fill:SetWidth(bar.length * share)
	end
	bar.fill:SetColorTexture(unpack(color))
	bar:SetShown(ns.db.durability)
end

local modern = {}

-- Draws one slot's ring, and its durability bar on panes that show
-- durability. Enchant and gem icons come in 8e.
function modern.drawSlot(pane, button, slot, iLevel, avgIlvl)
	local rings = markers(pane).ilvl
	local ring = rings[slot.name]
	if not ring then
		ring = makeRing(button, slot.side)
		rings[slot.name] = ring
	end
	ring.edge:SetColorTexture(unpack(ringColor(iLevel, avgIlvl)))
	ring.text:SetText(iLevel)
	ring:Show()
	if pane.showDurability then
		drawBar(pane, button, slot)
	end
end

-- Hides one slot's markers. Used when the slot is empty, and on the
-- style not in use.
function modern.hideSlot(pane, slotName)
	local m = markers(pane)
	if m.ilvl[slotName] then
		m.ilvl[slotName]:Hide()
	end
	if m.dura[slotName] then
		m.dura[slotName]:Hide()
	end
end

-- Redraws one slot's durability bar (see Display.lua's updateDurability).
function modern.drawDurability(pane, button, slot)
	drawBar(pane, button, slot)
end

-- Hides one slot's durability bar. Used when the slot is empty.
function modern.hideDurability(pane, slotName)
	local bar = markers(pane).dura[slotName]
	if bar then
		bar:Hide()
	end
end

-- Shows or hides a pane's durability bars (the durability setting). A bar
-- for an item without durability stays hidden; its frame is reused.
function modern.setDurabilityShown(pane, state)
	for slotName, bar in pairs(markers(pane).dura) do
		if state then
			local current = ns.fetchDura(slotName)
			bar:SetShown(current and current ~= -1)
		else
			bar:Hide()
		end
	end
end

ns.renderers.modern = modern
