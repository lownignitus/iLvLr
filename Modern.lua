-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: The Modern marker style: item level rings, durability bars, enchant and gem icons, and goal rings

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

-- Ring and durability bar colors: below, near, and above the average item
-- level (for bars: broken, low, fine), and done at the season max. The
-- colorblind set is the Okabe-Ito palette, used when the game's own "Use
-- Colorblind Mode" setting is on (see palette below).
local STANDARD = {
	low   = { 1.000, 0.290, 0.290 }, -- #ff4a4a red
	mid   = { 1.000, 0.820, 0.000 }, -- #ffd100 yellow
	high  = { 0.243, 0.878, 0.243 }, -- #3ee03e green
	done  = { 0.000, 0.800, 1.000 }, -- #00ccff light blue
}
local COLORBLIND = {
	low   = { 0.835, 0.369, 0.000 }, -- #D55E00 vermillion
	mid   = { 0.941, 0.894, 0.259 }, -- #F0E442 yellow
	high  = { 0.337, 0.706, 0.914 }, -- #56B4E9 sky blue
	done  = { 0.800, 0.475, 0.655 }, -- #CC79A7 reddish purple
}

-- The neutral ring color used when item level coloring is off.
local PLAIN = { 0.600, 0.600, 0.600 }

-- The colors to draw with: the colorblind set while the game's colorblind
-- mode (Options > Accessibility > Colors, CVar colorblindMode) is on.
-- Core.lua redraws when that setting changes.
local function palette()
	if C_CVar.GetCVarBool("colorblindMode") then
		return COLORBLIND
	end
	return STANDARD
end

-- The soft glow behind a ring at the season max: Blizzard's round glow,
-- tinted and added onto what is behind it, as its garrison shipyard does
-- (GarrisonShipyardUI.xml). Its size and strength are tuned by eye.
local GLOW_ATLAS = "BonusChest-CircleGlow"
local GLOW_SIZE  = 40
local GLOW_ALPHA = 0.8

-- The ring's dark center, matching the character pane's slot backgrounds.
local CENTER_COLOR = { 0.07, 0.055, 0.04 }

-- Durability bar: its thickness and gap from the slot button, in pixels at
-- UI scale 1, and its border and empty colors. It runs along the button's
-- inner edge, as long as the button, between the button and the ring.
local BAR_THICKNESS = 6
local BAR_GAP       = 2
local BAR_BORDER    = 1
local BAR_EDGE_COLOR  = { 0.290, 0.251, 0.212 } -- #4a4036
local BAR_EMPTY_COLOR = { 0.047, 0.039, 0.031 } -- #0c0a08

-- Enchant and gem icons: their size, their gap from the ring and from each
-- other, and their edge colors. A present enchant or gem shows in color
-- with a colored edge; a missing one is grayed out with a gray edge.
local ICON_SIZE = 16
local ICON_GAP  = 3
local ICON_EDGE = 1.5
local ICON_EDGE_ENCHANT = { 0.690, 0.486, 1.000 } -- #b07cff
local ICON_EDGE_GEM     = { 0.247, 0.816, 0.784 } -- #3fd0c8
local ICON_EDGE_MISSING = { 0.360, 0.360, 0.360 } -- #5c5c5c

-- Blizzard's enchanting and jewelcrafting symbols, from its world quest
-- profession icons (Constants.lua). The jewelcrafting one stands in for an
-- empty socket, which has no gem icon of its own.
local ENCHANT_ATLAS = "worldquest-icon-enchanting"
local SOCKET_ATLAS  = "worldquest-icon-jewelcrafting"

-- Where the ring sits relative to its slot button, by side of the pane:
-- the ring's point, the button's point, and which way it moves away from
-- the button (x and y). The gap between ring and button leaves room for the
-- durability bar; on panes without one (the inspect pane) the ring moves
-- in to where the bar would be.
local anchors = {
	left   = { "LEFT",   "RIGHT",  1, 0 },
	right  = { "RIGHT",  "LEFT",  -1, 0 },
	bottom = { "BOTTOM", "TOP",    0, 1 },
}
local RING_GAP        = 10
local RING_GAP_NO_BAR = 3

-- The markers already created on a pane, by kind and slot name, reused on
-- every redraw, kept under this style's own key like Legacy's.
local function markers(pane)
	if not pane.modern then
		pane.modern = { ilvl = {}, dura = {}, mod = {} }
	end
	return pane.modern
end

-- A texture of a round marker (ring or icon), inset from its edges, cut to
-- a circle.
local function makeCircle(frame, sublevel, inset)
	local tex = frame:CreateTexture(nil, "ARTWORK", nil, sublevel)
	tex:SetPoint("TOPLEFT", inset, -inset)
	tex:SetPoint("BOTTOMRIGHT", -inset, inset)
	local mask = frame:CreateMaskTexture()
	mask:SetTexture(CIRCLE_MASK, MASK_WRAP, MASK_WRAP)
	mask:SetAllPoints(tex)
	tex:AddMaskTexture(mask)
	return tex
end

local function makeRing(button, side, hasBar)
	local ring = CreateFrame("Frame", nil, button)
	ring:SetSize(RING_SIZE, RING_SIZE)
	local a = anchors[side]
	local gap = hasBar and RING_GAP or RING_GAP_NO_BAR
	ring:SetPoint(a[1], button, a[2], a[3] * gap, a[4] * gap)

	-- The glow sits behind everything else on the ring, hidden until the
	-- item reaches the season max.
	ring.glow = ring:CreateTexture(nil, "BACKGROUND")
	ring.glow:SetAtlas(GLOW_ATLAS)
	ring.glow:SetSize(GLOW_SIZE, GLOW_SIZE)
	ring.glow:SetPoint("CENTER")
	ring.glow:SetBlendMode("ADD")
	ring.glow:SetAlpha(GLOW_ALPHA)
	ring.glow:Hide()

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

-- The edge color for an item level, and whether it glows. At or above the
-- season max an item is done: light blue with a glow, whatever the average.
-- Otherwise it is colored against avgIlvl (see fetchAverageIlvl), with the
-- same 10 level thresholds as Legacy.
local function ringColor(iLevel, avgIlvl)
	local colors = palette()
	if not ns.db.color then
		return PLAIN
	elseif iLevel >= ns.seasonMaxIlvl then
		return colors.done, true
	elseif iLevel <= avgIlvl - 10 then
		return colors.low
	elseif iLevel >= avgIlvl + 10 then
		return colors.high
	end
	return colors.mid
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

	local colors = palette()
	local share, color
	if current == 0 then
		share, color = 1, colors.low
	elseif current / maximum > 0.25 then
		share, color = current / maximum, colors.high
	else
		share, color = current / maximum, colors.mid
	end
	if bar.vertical then
		bar.fill:SetHeight(bar.length * share)
	else
		bar.fill:SetWidth(bar.length * share)
	end
	bar.fill:SetColorTexture(unpack(color))
	bar:SetShown(ns.db.durability)
end

-- Which way a slot's icons run from its ring: toward the model for the
-- side columns, and outward from the pair of weapons. 1 is right, -1 left.
local function iconDirection(slot)
	if slot.side == "left" or slot.name == "SecondaryHandSlot" then
		return 1
	end
	return -1
end

-- Creates a round icon: a colored edge with the icon cut round inside it.
-- Placed beside the ring in direction dir, in the given row (1 for the
-- enchant, 2 for gems) and column (the socket number). The two rows are
-- centered on the ring, so they reach equally above and below it.
local ICON_ROW_GAP = 2
local ICON_TOP = (2 * ICON_SIZE + ICON_ROW_GAP - RING_SIZE) / 2

-- Shows an icon's tooltip. A gem shows its own item tooltip; an enchant
-- shows its line from the item's tooltip, in that line's color. A missing
-- one says so in gray. What the icon stands for is read on hover, from the
-- slot, socket and pane drawIcons stored on it, so it is always current.
local function showIconTooltip(icon)
	GameTooltip:SetOwner(icon, "ANCHOR_RIGHT")
	if icon.socket then
		local gemLink = icon.present and ns.fetchGemLink(icon.slotName, icon.pane.unit, icon.socket)
		if gemLink then
			GameTooltip:SetHyperlink(gemLink)
		else
			GameTooltip_SetTitle(GameTooltip, "Empty socket", DISABLED_FONT_COLOR)
		end
	else
		if icon.present then
			local text, color = ns.fetchEnchantText(icon.slotName, icon.pane.unit)
			GameTooltip_SetTitle(GameTooltip, text or "Enchanted", color or GREEN_FONT_COLOR)
		else
			GameTooltip_SetTitle(GameTooltip, "No enchant", DISABLED_FONT_COLOR)
		end
	end
	GameTooltip:Show()
end

local function makeIcon(ring, dir, row, column)
	local icon = CreateFrame("Frame", nil, ring)
	icon:SetSize(ICON_SIZE, ICON_SIZE)
	local x = dir * (ICON_GAP + (column - 1) * (ICON_SIZE + ICON_GAP))
	local y = ICON_TOP - (row - 1) * (ICON_SIZE + ICON_ROW_GAP)
	if dir > 0 then
		icon:SetPoint("TOPLEFT", ring, "TOPRIGHT", x, y)
	else
		icon:SetPoint("TOPRIGHT", ring, "TOPLEFT", x, y)
	end
	icon.edge = makeCircle(icon, 0, 0)
	icon.art = makeCircle(icon, 1, ICON_EDGE)

	-- Hovering shows a tooltip. Motion only, so clicks pass through to the
	-- character model underneath.
	icon:EnableMouseMotion(true)
	icon:SetScript("OnEnter", showIconTooltip)
	icon:SetScript("OnLeave", GameTooltip_Hide)
	return icon
end

-- Shows an icon in color with a colored edge, or grayed out with a gray
-- edge when what it stands for is missing.
local function setIconPresent(icon, present, edgeColor)
	icon.present = present
	icon.art:SetDesaturated(not present)
	icon.art:SetAlpha(present and 1 or 0.6)
	icon.edge:SetColorTexture(unpack(present and edgeColor or ICON_EDGE_MISSING))
	icon:Show()
end

-- Draws a slot's enchant and gem icons beside its ring. The enchant icon
-- shows only on slots that take an enchant (see getEnchantStatus), and one
-- gem icon per socket: the gem's own icon, or a gray socket when empty.
local function drawIcons(pane, ring, slot)
	local mods = markers(pane).mod
	local m = mods[slot.name]
	if not m then
		m = { gems = {} }
		mods[slot.name] = m
	end
	local dir = iconDirection(slot)

	local canEnchant, isEnchanted = ns.getEnchantStatus(slot.name, pane.unit)
	if canEnchant then
		if not m.enchant then
			m.enchant = makeIcon(ring, dir, 1, 1)
			m.enchant.art:SetAtlas(ENCHANT_ATLAS)
		end
		m.enchant.pane, m.enchant.slotName = pane, slot.name
		setIconPresent(m.enchant, tonumber(isEnchanted) > 0, ICON_EDGE_ENCHANT)
	elseif m.enchant then
		m.enchant:Hide()
	end

	local gemIDs = ns.fetchGemIDs(slot.name, pane.unit)
	for i, gemID in ipairs(gemIDs) do
		local icon = m.gems[i]
		if not icon then
			icon = makeIcon(ring, dir, 2, i)
			m.gems[i] = icon
		end
		icon.pane, icon.slotName, icon.socket = pane, slot.name, i
		local gemIcon = gemID > 0 and C_Item.GetItemIconByID(gemID)
		if gemIcon then
			-- An atlas sets its own texture coordinates; reset them so a gem
			-- shown after an empty socket is not cropped to the atlas piece.
			icon.art:SetTexture(gemIcon)
			icon.art:SetTexCoord(0, 1, 0, 1)
		else
			icon.art:SetAtlas(SOCKET_ATLAS)
		end
		setIconPresent(icon, gemID > 0, ICON_EDGE_GEM)
	end
	for i = #gemIDs + 1, #m.gems do
		m.gems[i]:Hide()
	end
end

-- Hides a slot's enchant and gem icons.
local function hideIcons(pane, slotName)
	local m = markers(pane).mod[slotName]
	if m then
		if m.enchant then
			m.enchant:Hide()
		end
		for _, icon in ipairs(m.gems) do
			icon:Hide()
		end
	end
end

-- Goal rings in Blizzard's Item Level row on the character pane
-- (CharacterStatsPane.ItemLevelFrame, 187 by 29 units): season max at the
-- row's left end, next dungeon then next raid at its right end, as in the
-- mockup. Sizes in units at UI scale 1: the rings match the slot rings
-- and nearly fill the row's height (29), so the symbols inside are big
-- enough to make out. In-progress rings are amber; a met goal is a full
-- ring in the done color.
local GOAL_SIZE  = 26
local GOAL_EDGE  = 3
local GOAL_INSET = 7 -- from the row's ends
local GOAL_GAP   = 5 -- between the dungeon and raid rings
local GOAL_ICON  = GOAL_SIZE - 2 * GOAL_EDGE -- fills the center
local GOAL_COLOR        = { 0.910, 0.722, 0.290 } -- #e8b84a amber
local GOAL_TRACK_COLOR  = { 0.227, 0.192, 0.161 } -- #3a3129
local GOAL_CENTER_COLOR = { 0.059, 0.043, 0.031 } -- #0f0b08

-- Each goal's symbol: an atlas, or an icon file. Dungeon and Raid are the
-- world map's entrance pins (MapLegendData). The season max is the
-- Blacksmithing icon, an anvil, since it is about gear; picked in game
-- from several candidates.
local GOAL_SYMBOL = {
	level   = { atlas = "Garr_LevelUpgradeArrow" },
	season  = { file  = "Interface\\Icons\\Trade_BlackSmithing" },
	dungeon = { atlas = "Dungeon" },
	raid    = { atlas = "Raid" },
}

-- Each goal ring's tooltip title, by goal key, as in the mockup.
local GOAL_TITLE = {
	level   = "Max level",
	season  = "Season maximum",
	dungeon = "Next dungeon",
	raid    = "Next raid",
}

-- The max level ring's tooltip: the player's level against max level,
-- and what max level unlocks, so leveling players learn the goal rings
-- exist. A player who has turned experience off is told so, since the
-- ring then stays where it is.
local function addLevelTooltip(goal, current)
	local level = floor(current)
	GameTooltip_AddNormalLine(GameTooltip,
		format("Level %d of %d: %d to go", level, goal.required, goal.required - level))
	if IsXPUserDisabled() then
		GameTooltip_AddColoredLine(GameTooltip, "Experience gain is turned off", RED_FONT_COLOR)
	end
	GameTooltip_AddBlankLineToTooltip(GameTooltip)
	GameTooltip_AddDisabledLine(GameTooltip,
		"At max level, goal rings appear here for the next Heroic dungeon, the next Raid Finder, and the season's maximum item level.",
		true)
end

-- An item level goal's tooltip: what it is, the item level it requires
-- against the player's, and how far along the ring is. A ring not reached
-- yet (still below where it starts) says where it starts instead of 0%.
local function addItemLevelTooltip(goal, progress, met, current)
	local average = floor(current)
	GameTooltip_AddHighlightLine(GameTooltip, goal.name)
	if met then
		GameTooltip_AddColoredLine(GameTooltip,
			format("Requires %d, you have %d: met", goal.required, average), GREEN_FONT_COLOR)
		return
	end
	GameTooltip_AddNormalLine(GameTooltip,
		format("Requires %d, you have %d: %d to go", goal.required, average, goal.required - average))
	if current < goal.from then
		if goal.previous then
			GameTooltip_AddDisabledLine(GameTooltip,
				format("Starts at %d, after %s", goal.from, goal.previous))
		else
			GameTooltip_AddDisabledLine(GameTooltip, format("Starts at %d", goal.from))
		end
	else
		GameTooltip_AddDisabledLine(GameTooltip,
			format("%d%% of the way from %d", floor(progress * 100), goal.from))
	end
end

-- Shows a goal ring's tooltip. The goal is the one drawGoals stored on the
-- ring; progress is read on hover, so it is always current.
local function showGoalTooltip(ring)
	local goal = ring.goal
	local progress, met, current = ns.goalProgress(goal)
	GameTooltip:SetOwner(ring, "ANCHOR_RIGHT")
	GameTooltip_SetTitle(GameTooltip, GOAL_TITLE[goal.key])
	if goal.key == "level" then
		addLevelTooltip(goal, current)
	else
		addItemLevelTooltip(goal, progress, met, current)
	end
	GameTooltip:Show()
end

-- Creates one goal ring: a dark track, the progress swept over it
-- clockwise from the top, a dark center on top of both, and the symbol.
local function makeGoalRing(row, key)
	local ring = CreateFrame("Frame", nil, row)
	ring:SetSize(GOAL_SIZE, GOAL_SIZE)

	-- Hovering shows the goal's tooltip instead of the Item Level row's.
	-- Motion only, as on the enchant and gem icons, so clicks are not taken.
	ring:EnableMouseMotion(true)
	ring:SetScript("OnEnter", showGoalTooltip)
	ring:SetScript("OnLeave", GameTooltip_Hide)

	ring.track = makeCircle(ring, 0, 0)
	ring.track:SetColorTexture(unpack(GOAL_TRACK_COLOR))

	-- The progress is a Cooldown frame paused partway through its sweep,
	-- which is how Blizzard draws its delve companion's experience ring
	-- (CooldownFrame_SetDisplayAsPercentage). Reversed, as there, so the
	-- swept part is the progress rather than what remains. The round mask
	-- as its swipe texture makes the sweep round, as on Blizzard's gamepad
	-- action buttons (ActionBarButton.lua).
	ring.fill = CreateFrame("Cooldown", nil, ring)
	ring.fill:SetAllPoints()
	ring.fill:SetSwipeTexture(CIRCLE_MASK)
	ring.fill:SetReverse(true)
	ring.fill:SetDrawEdge(false)
	ring.fill:SetDrawBling(false)
	ring.fill:SetHideCountdownNumbers(true)

	-- The center and symbol sit on a frame above the sweep, so the sweep
	-- shows only around the edge.
	local top = CreateFrame("Frame", nil, ring)
	top:SetAllPoints()
	top:SetFrameLevel(ring.fill:GetFrameLevel() + 1)
	local center = makeCircle(top, 0, GOAL_EDGE)
	center:SetColorTexture(unpack(GOAL_CENTER_COLOR))
	local symbol = GOAL_SYMBOL[key]
	if symbol.file then
		-- An icon file is a full square picture, so it is cut round to the
		-- ring's center, like the gem icons; otherwise its corners would
		-- cover the ring's edge.
		ring.icon = makeCircle(top, 1, GOAL_EDGE)
		ring.icon:SetTexture(symbol.file)
	else
		-- An atlas symbol is a shape on a clear background and needs no mask.
		ring.icon = top:CreateTexture(nil, "OVERLAY")
		ring.icon:SetAtlas(symbol.atlas)
		ring.icon:SetSize(GOAL_ICON, GOAL_ICON)
		ring.icon:SetPoint("CENTER")
	end
	return ring
end

-- The three goal rings by goal key, created the first time they are drawn.
local goalRings

local function getGoalRings()
	if not goalRings then
		local row = CharacterStatsPane.ItemLevelFrame
		goalRings = {
			level   = makeGoalRing(row, "level"),
			season  = makeGoalRing(row, "season"),
			dungeon = makeGoalRing(row, "dungeon"),
			raid    = makeGoalRing(row, "raid"),
		}
		-- The max level ring takes the season max's place; the two never
		-- show together.
		goalRings.level:SetPoint("LEFT", row, "LEFT", GOAL_INSET, 0)
		goalRings.season:SetPoint("LEFT", row, "LEFT", GOAL_INSET, 0)
		goalRings.raid:SetPoint("RIGHT", row, "RIGHT", -GOAL_INSET, 0)
		goalRings.dungeon:SetPoint("RIGHT", goalRings.raid, "LEFT", -GOAL_GAP, 0)
	end
	return goalRings
end

local modern = {}

-- Draws one slot's ring, its enchant and gem icons, and its durability bar
-- on panes that show durability.
function modern.drawSlot(pane, button, slot, iLevel, avgIlvl)
	local rings = markers(pane).ilvl
	local ring = rings[slot.name]
	if not ring then
		ring = makeRing(button, slot.side, pane.showDurability)
		rings[slot.name] = ring
	end
	local color, glow = ringColor(iLevel, avgIlvl)
	ring.edge:SetColorTexture(unpack(color))
	-- The glow takes the done color, which differs in colorblind mode.
	ring.glow:SetVertexColor(unpack(color))
	ring.glow:SetShown(glow == true)
	ring.text:SetText(iLevel)
	ring:Show()
	drawIcons(pane, ring, slot)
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
	hideIcons(pane, slotName)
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

-- Draws the goal rings (see Goals.lua). A goal fetchGoals leaves out, such
-- as one whose requirement hasn't loaded, keeps its ring hidden.
function modern.drawGoals()
	local rings = getGoalRings()
	for _, ring in pairs(rings) do
		ring:Hide()
	end
	for _, goal in ipairs(ns.fetchGoals()) do
		local ring = rings[goal.key]
		local progress, met = ns.goalProgress(goal)
		ring.goal = goal
		if met then
			-- A full ring: the track itself in the done color, no sweep.
			ring.track:SetColorTexture(unpack(palette().done))
			ring.fill:Hide()
		else
			ring.track:SetColorTexture(unpack(GOAL_TRACK_COLOR))
			ring.fill:SetSwipeColor(unpack(GOAL_COLOR))
			ring.fill:Show()
			CooldownFrame_SetDisplayAsPercentage(ring.fill, progress)
		end
		ring:Show()
	end
end

-- Hides the goal rings, if they have been created.
function modern.hideGoals()
	if goalRings then
		for _, ring in pairs(goalRings) do
			ring:Hide()
		end
	end
end

ns.renderers.modern = modern
