-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: The Modern marker style: item level rings (durability and enchant/gem icons to come)

local addonName, ns = ...

ns.renderers = ns.renderers or {}

-- Ring size and the width of its colored edge, in pixels at UI scale 1.
local RING_SIZE  = 26
local RING_EDGE  = 2
local RING_FONT  = 10

-- How far right to shift the number, in pixels. The font's digits carry
-- spacing on their right side, so centered text looks slightly left of
-- center. Tuned by eye in game.
local RING_TEXT_NUDGE = 1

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

-- Where the ring sits relative to its slot button, by side of the pane:
-- the ring's point, the button's point, then x and y offsets. The gap
-- between ring and button leaves room for 8d's durability bar.
local anchors = {
	left   = { "LEFT",   "RIGHT", 10,  0 },
	right  = { "RIGHT",  "LEFT", -10,  0 },
	bottom = { "BOTTOM", "TOP",    0, 10 },
}

-- The rings already created on a pane, by slot name, reused on every
-- redraw, kept under this style's own key like Legacy's.
local function markers(pane)
	if not pane.modern then
		pane.modern = { ilvl = {} }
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

	-- The number fills the whole ring, shifted right by RING_TEXT_NUDGE, and
	-- is centered inside it, so 1, 2 and 3 digit numbers all sit in the
	-- middle. Word wrap is off so a wide number never breaks onto a second
	-- line.
	ring.text = ring:CreateFontString(nil, "OVERLAY")
	ring.text:SetFont("Fonts\\FRIZQT__.TTF", RING_FONT, "OUTLINE")
	ring.text:SetPoint("TOPLEFT", ring, "TOPLEFT", RING_TEXT_NUDGE, 0)
	ring.text:SetPoint("BOTTOMRIGHT", ring, "BOTTOMRIGHT", RING_TEXT_NUDGE, 0)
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

local modern = {}

-- Draws one slot's ring. Durability and enchant/gem icons come in 8d and 8e.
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
end

-- Hides one slot's markers. Used when the slot is empty, and on the
-- style not in use.
function modern.hideSlot(pane, slotName)
	local ring = markers(pane).ilvl[slotName]
	if ring then
		ring:Hide()
	end
end

-- Durability has no Modern marker until 8d.
function modern.drawDurability(pane, button, slot) end
function modern.hideDurability(pane, slotName) end
function modern.setDurabilityShown(pane, state) end

ns.renderers.modern = modern
