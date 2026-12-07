-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Draws item level, durability and enchant/gem markers on the character and inspect panes

local addonName, ns = ...

-- The panes iLvLr draws on. Each has the unit whose gear it shows, the
-- prefix of its slot button names (CharacterHeadSlot, InspectHeadSlot),
-- whether it shows durability (only readable for the player), and the
-- marker frames already created for each slot, reused on every redraw.
-- The inspect pane's unit is set each time an inspect is drawn.
local panes = {
	character = { unit = "player", prefix = "Character", showDurability = true,
		ilvl = {}, dura = {}, mod = {} },
	inspect   = { unit = nil,      prefix = "Inspect",   showDurability = false,
		ilvl = {}, dura = {}, mod = {} },
}

-- Where each marker sits relative to its slot button, by side of the pane:
-- the anchor point, then x and y offsets for left, right and bottom slots.
local anchors = {
	ilvl = { point = "CENTER", left = { 38, -1 }, right = { -38, -1 }, bottom = { 0, 41 } },
	dura = { point = "BOTTOM", left = { 38,  0 }, right = { -38,  0 }, bottom = { 0, 42 } },
	mod  = { point = "TOP",    left = { 38, -3 }, right = { -38, -3 }, bottom = { 0, 39 } },
}

local function placeMarker(marker, kind, frame, side)
	local a = anchors[kind]
	marker:SetPoint(a.point, frame, a.point, a[side][1], a[side][2])
end

-- Hides every marker drawn on a slot of a pane. Used when the slot is empty.
local function hideSlot(pane, name)
	if pane.ilvl[name] then
		pane.ilvl[name]:Hide()
	end
	if pane.dura[name] then
		pane.dura[name]:Hide()
	end
	if pane.mod[name] then
		pane.mod[name]:Hide()
	end
end

-- Redraws every marker on every slot of a pane, with item levels colored
-- against avgIlvl, and hides the markers of empty slots. Slot buttons are
-- looked up by name here, because the inspect pane's buttons only exist
-- once Blizzard has loaded its inspect UI.
local function updatePane(pane, avgIlvl)
	for _, slot in ipairs(ns.slots) do
		local button = _G[pane.prefix .. slot.name]
		local iLevel = ns.fetchIlvl(slot.name, pane.unit)
		if iLevel then
			ns.makeIlvl(pane, button, slot.name, slot.side, iLevel, avgIlvl)
			if pane.showDurability then
				ns.makeDurability(pane, button, slot.name, slot.side)
			end
			ns.makeMod(pane, button, slot.name, slot.side)
		else
			hideSlot(pane, slot.name)
		end
	end
end

-- Redraws the character pane.
function ns.updateAll()
	updatePane(panes.character, ns.fetchAverageIlvl())
end

-- The side panel showing the inspected player's average item level, made
-- by createInspectPanel once Blizzard's inspect UI has loaded.
local inspectPanel

-- Gap between the inspect frame's right edge and the side panel.
local INSPECT_PANEL_GAP = 2

-- Blizzard places windows side by side using each window's width, which for
-- the inspect frame does not include the side panel, so a window opened
-- next to it (the character pane) would cover the panel. While the panel is
-- shown, count it as extra width of the inspect frame, then have Blizzard
-- reposition the open windows. This is how Blizzard's own world map makes
-- room for its quest log (QuestLogOwnerMixin:SetQuestLogPanelShown).
local function reserveInspectPanelSpace(width)
	SetUIPanelAttribute(InspectFrame, "extraWidth", width)
	if InspectFrame:IsShown() then
		UpdateUIPanelPositions(InspectFrame)
	end
end

-- Creates the inspect side panel from iLvLrInspectPanelTemplate, attached to
-- the inspect frame's right edge. Its parent is the inspect frame's Character
-- tab, so Blizzard hides it along with that tab on the PvP and Guild tabs.
function ns.createInspectPanel()
	inspectPanel = CreateFrame("Frame", nil, InspectPaperDollFrame, "iLvLrInspectPanelTemplate")
	inspectPanel:SetPoint("TOPLEFT", InspectFrame, "TOPRIGHT", INSPECT_PANEL_GAP, 0)
	inspectPanel:Hide()
	inspectPanel:SetScript("OnShow", function(self)
		reserveInspectPanelSpace(self:GetWidth() + INSPECT_PANEL_GAP)
	end)
	inspectPanel:SetScript("OnHide", function()
		reserveInspectPanelSpace(0)
	end)
end

-- Redraws the inspect pane for unit, with item levels colored against that
-- player's own average, rounded down like the character pane's, and shows
-- that average in the side panel.
function ns.updateInspect(unit)
	local pane = panes.inspect
	local avgIlvl = floor(C_PaperDollInfo.GetInspectItemLevel(unit))
	pane.unit = unit
	updatePane(pane, avgIlvl)
	if inspectPanel then
		inspectPanel.ItemLevel.Value:SetText(avgIlvl)
		inspectPanel:Show()
	end
end

-- Hides every inspect marker and the side panel, so the last player's
-- values are not shown for the next one before their data arrives.
function ns.hideInspect()
	for _, slot in ipairs(ns.slots) do
		hideSlot(panes.inspect, slot.name)
	end
	if inspectPanel then
		inspectPanel:Hide()
	end
end

-- Redraws only the character pane's durability markers. Durability changes
-- on its own (damage, repairs), so this skips the full pass for them.
function ns.updateDurability()
	local pane = panes.character
	for _, slot in ipairs(ns.slots) do
		if ns.fetchIlvl(slot.name, pane.unit) then
			ns.makeDurability(pane, _G[pane.prefix .. slot.name], slot.name, slot.side)
		elseif pane.dura[slot.name] then
			pane.dura[slot.name]:Hide()
		end
	end
end

-- Draws a slot's item level, colored against avgIlvl (see fetchAverageIlvl).
function ns.makeIlvl(pane, frame, slotName, side, iLevel, avgIlvl)
	local iLvl = pane.ilvl[slotName]

	if not iLvl then
		iLvl = CreateFrame("Frame", nil, frame, "BackdropTemplate")
		placeMarker(iLvl, "ilvl", frame, side)
		
		iLvl:SetSize(10,10)
		iLvl:SetBackdrop({bgFile = nil, edgeFile = nil, tile = false, tileSize = 32, edgeSize = 0, insets = {left = 0, right = 0, top = 0, bottom = 0}})
		iLvl:SetBackdropColor(0,0,0,0)
		
		local iLvlText = iLvl:CreateFontString(nil, "ARTWORK")
		iLvlText:SetFont("Fonts\\FRIZQT__.TTF", 13, "OUTLINE")
		iLvlText:SetPoint("CENTER", iLvl, "CENTER", 0, 0)
		iLvl.text = iLvlText
	end
	
	if ns.db.color == true then
		if iLevel <= avgIlvl - 10 then
			iLvl.text:SetFormattedText("|cffff0000%i|r", iLevel)
		elseif iLevel >= avgIlvl + 10 then
			iLvl.text:SetFormattedText("|cff00ff00%i|r", iLevel)
		else
			iLvl.text:SetFormattedText("|cffffffff%i|r", iLevel)
		end
	elseif ns.db.color == false then
		iLvl.text:SetFormattedText("|cffffffff%i|r", iLevel)
	end

	pane.ilvl[slotName] = iLvl

	iLvl:Show()
end

function ns.makeDurability(pane, frame, slot, side)
	local iDura = pane.dura[slot]
	if not iDura then
		iDura = CreateFrame("Frame", nil, frame, "BackdropTemplate")
		
		placeMarker(iDura, "dura", frame, side)
		
		iDura:SetSize(10,10)
		iDura:SetBackdrop({bgFile = nil, edgeFile = nil, tile = false, tileSize = 32, edgeSize = 0, insets = {left = 0, right = 0, top = 0, bottom = 0}})
		iDura:SetBackdropColor(0,0,0,0)
		
		local iDuraText = iDura:CreateFontString(nil, "ARTWORK")
		iDuraText:SetFont("Fonts\\FRIZQT__.TTF", 13, "OUTLINE")
		iDuraText:SetPoint("CENTER", iDura, "CENTER", 0, 0)
		iDura.text = iDuraText
		pane.dura[slot] = iDura
	end

	local itemDurability, itemMaxDurability = ns.fetchDura(slot)
	
	if itemDurability == -1 and itemMaxDurability == -1 then
		iDura.text:SetFormattedText("|cffffffff|r")
	else
		if itemDurability then
			local itemDurabilityPercentage = (itemDurability / itemMaxDurability) * 100
			if itemDurabilityPercentage > 25 then
				iDura.text:SetFormattedText("|cff00ff00%i%%|r", itemDurabilityPercentage)
				elseif itemDurabilityPercentage > 0 and itemDurabilityPercentage <= 25 then
				iDura.text:SetFormattedText("|cffffff00%i%%|r", itemDurabilityPercentage)
			elseif itemDurabilityPercentage == 0 then
				iDura.text:SetFormattedText("|cffff0000%i%%|r", itemDurabilityPercentage)
			end
		else
			iDura.text:SetFormattedText("")
		end
	end
	
	if ns.db.durability == true then
		iDura:Show()
	else
		iDura:Hide()
	end
end

function ns.makeMod(pane, frame, slot, side)
	local foundGems, numSockets, isEnchanted, canEnchant
	local iMod   = {}
	iMod = pane.mod[slot]
	if not iMod then
		iMod = CreateFrame("Frame", nil, frame, "BackdropTemplate")
		
		placeMarker(iMod, "mod", frame, side)

		iMod:SetSize(10,10)
		iMod:SetBackdrop({bgFile = nil, edgeFile = nil, tile = false, tileSize = 32, edgeSize = 0, insets = {left = 0, right = 0, top = 0, bottom = 0}})
		iMod:SetBackdropColor(0,0,0,0)
		
		local iModText = iMod:CreateFontString(nil, "ARTWORK")
		iModText:SetFont("Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
		iModText:SetPoint("CENTER", iMod, "CENTER", 0, 0)
		iMod.text      = iModText
	end	

	foundGems = ns.fetchGem(slot, pane.unit)
	numSockets = ns.fetchSocketCount(slot, pane.unit)
	canEnchant, isEnchanted = ns.getEnchantStatus(slot, pane.unit)

	isEnchanted = tonumber(isEnchanted)
		
	if numSockets > 0 and canEnchant == true then
		if isEnchanted == 0 and foundGems < numSockets then -- Missing (Red) Enchant and Gem
			iMod.text:SetFormattedText("|cffff0000%s|r|cffff0000%s|r", "E", "G")
		elseif isEnchanted == 0 and foundGems == numSockets then -- Missing (Red) Enchant, Found (Green) Gem
			iMod.text:SetFormattedText("|cffff0000%s|r|cff00ff00%s|r", "E", "G")
		elseif isEnchanted > 0 and foundGems < numSockets then -- Found (Green) Enchant, Missing(Red) Gem
			iMod.text:SetFormattedText("|cff00ff00%s|r|cffff0000%s|r", "E", "G")
		elseif isEnchanted > 0 and foundGems == numSockets then -- Found (Green) Enchant and Gem
			iMod.text:SetFormattedText("|cff00ff00%s|r|cff00ff00%s|r", "E", "G")
		end
	elseif numSockets > 0 and canEnchant == false then
		if foundGems < numSockets then -- Missing (Red) Gem
			iMod.text:SetFormattedText("|cffff0000%s|r", "G")
		elseif foundGems == numSockets then -- Found (Green) Gem
			iMod.text:SetFormattedText("|cff00ff00%s|r", "G")
		end
	elseif numSockets == 0 and canEnchant == true then
		if isEnchanted == 0 then -- Missing (Red) Enchant
			iMod.text:SetFormattedText("|cffff0000%s|r", "E")
		elseif isEnchanted > 0 then -- Found (Green) Enchant
			iMod.text:SetFormattedText("|cff00ff00%s|r", "E")
		end
	elseif numSockets == 0 and canEnchant == false then
		iMod.text:SetFormattedText("")
	end
		
	pane.mod[slot] = iMod
		
	iMod:Show()
end

-- Shows or hides the durability markers. Only the character pane has them.
function ns.iDuraToggle(state)
	for k, v in pairs(panes.character.dura) do
		if state == true then
			v:Show()
		elseif state == false then
			v:Hide()
		end
	end
end
