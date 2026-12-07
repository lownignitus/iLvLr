-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: The Legacy marker style: item level, durability and E/G drawn as text

local addonName, ns = ...

-- Marker styles, by the name stored in iLvLrDB.style. Display.lua draws
-- with the one the player picked. Each style's file adds itself here.
ns.renderers = ns.renderers or {}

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

-- The text markers already created on a pane, by slot name, reused on every
-- redraw. They live on the pane under this style's own key, so another
-- style's markers on the same pane never mix with them.
local function markers(pane)
	if not pane.legacy then
		pane.legacy = { ilvl = {}, dura = {}, mod = {} }
	end
	return pane.legacy
end

-- Draws a slot's item level, colored against avgIlvl (see fetchAverageIlvl).
local function makeIlvl(pane, frame, slotName, side, iLevel, avgIlvl)
	local iLvl = markers(pane).ilvl[slotName]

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

	markers(pane).ilvl[slotName] = iLvl

	iLvl:Show()
end

local function makeDurability(pane, frame, slot, side)
	local iDura = markers(pane).dura[slot]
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
		markers(pane).dura[slot] = iDura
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

local function makeMod(pane, frame, slot, side)
	local foundGems, numSockets, isEnchanted, canEnchant
	local iMod   = {}
	iMod = markers(pane).mod[slot]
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
		
	markers(pane).mod[slot] = iMod
		
	iMod:Show()
end

local legacy = {}

-- Draws every marker on one slot. Durability only on panes that show it.
function legacy.drawSlot(pane, button, slot, iLevel, avgIlvl)
	makeIlvl(pane, button, slot.name, slot.side, iLevel, avgIlvl)
	if pane.showDurability then
		makeDurability(pane, button, slot.name, slot.side)
	end
	makeMod(pane, button, slot.name, slot.side)
end

-- Hides every marker on one slot. Used when the slot is empty.
function legacy.hideSlot(pane, slotName)
	local m = markers(pane)
	if m.ilvl[slotName] then
		m.ilvl[slotName]:Hide()
	end
	if m.dura[slotName] then
		m.dura[slotName]:Hide()
	end
	if m.mod[slotName] then
		m.mod[slotName]:Hide()
	end
end

-- Redraws one slot's durability marker (see Display.lua's updateDurability).
function legacy.drawDurability(pane, button, slot)
	makeDurability(pane, button, slot.name, slot.side)
end

-- Hides one slot's durability marker. Used when the slot is empty.
function legacy.hideDurability(pane, slotName)
	local m = markers(pane).dura[slotName]
	if m then
		m:Hide()
	end
end

-- Shows or hides a pane's durability markers (the durability setting).
function legacy.setDurabilityShown(pane, state)
	for k, v in pairs(markers(pane).dura) do
		if state == true then
			v:Show()
		elseif state == false then
			v:Hide()
		end
	end
end

ns.renderers.legacy = legacy
