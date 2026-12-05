-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Draws item level, durability and enchant/gem markers on the character pane

local addonName, ns = ...

-- Frames already created for each slot, reused on every redraw. These are
-- local to this file: only the drawing code below touches them.
local iEqAvg

local iLvlFrames   = {}
local iDuraFrames  = {}
local iModFrames   = {}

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

function ns.iLvLrOnLoad()
	--print("in OnLoad")
	for _, slot in ipairs(ns.slots) do
		local v = slot.name
		--print("k: " .. k .. ", v: " .. v)
		local iLevel = ns.fetchIlvl(v, "player")
		if iLevel then
			ns.makeIlvl(slot.button, v, slot.side)
			ns.makeDurability(slot.button, v, slot.side)
			ns.makeMod(slot.button, v, slot.side)
		end
	end
end

function ns.iLvLrOnItemUpdate()
	--print("in OnItemUpdate")
	for _, slot in ipairs(ns.slots) do
		local v = slot.name
		local iLevel = ns.fetchIlvl(v, "player")
		if iLevel then
			ns.makeIlvl(slot.button, v, slot.side)
			ns.makeDurability(slot.button, v, slot.side)
			ns.makeMod(slot.button, v, slot.side)
		else
			if iLvlFrames[v] then
				iLvlFrames[v]:Hide()
			end
			if iDuraFrames[v] then
				iDuraFrames[v]:Hide()
			end
			if iModFrames[v] then
				iModFrames[v]:Hide()
			end
		end
	end
end

function ns.iLvLrOnDuraUpdate()
	--print("in OnDuraUpdate")
	for _, slot in ipairs(ns.slots) do
		local v = slot.name
		local iLevel = ns.fetchIlvl(v, "player")
		if iLevel then
			ns.makeDurability(slot.button, v, slot.side)
		else
			if iDuraFrames[v] then
				iDuraFrames[v]:Hide()
			end
		end
	end
end

function ns.iLvLrOnModUpdate()
	for _, slot in ipairs(ns.slots) do
		local v = slot.name
		local iLevel = ns.fetchIlvl(v, "player")
		if iLevel then
			ns.makeMod(slot.button, v, slot.side)
		else
			if iModFrames[v] then
				iModFrames[v]:Hide()
			end
		end
	end
end

function ns.makeIlvl(frame, slotName, side)
	--print("in makeText")
	-- Use the same average the character pane shows (PaperDollFrame.lua):
	-- the equipped average, raised to any minimum item level, rounded down.
	local _, avgEquipped = GetAverageItemLevel()
	iEqAvg = floor(math.max(C_PaperDollInfo.GetMinItemLevel() or 0, avgEquipped))
	
	local iLvl = iLvlFrames[slotName]

	--print("Slot: " .. slotName .. ", iLevel: " .. iLevel)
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
	
	local itemLink = GetInventoryItemLink("player", C_PaperDollInfo.GetInventorySlotInfo(slotName))
	local iLevel = ns.getIlvlTooltip(itemLink)

	--print("Slot " .. slotName .. ": ilvl :")
	--print(iLevel)
	if iColorState == true then
		if iLevel <= iEqAvg - 10 then
			iLvl.text:SetFormattedText("|cffff0000%i|r", iLevel)
		elseif iLevel >= iEqAvg + 10 then
			iLvl.text:SetFormattedText("|cff00ff00%i|r", iLevel)
		else
			iLvl.text:SetFormattedText("|cffffffff%i|r", iLevel)
		end
	elseif iColorState == false then
		iLvl.text:SetFormattedText("|cffffffff%i|r", iLevel)
	end

	iLvlFrames[slotName] = iLvl

	iLvl:Show()
end

function ns.makeDurability(frame, slot, side)
	--print("in makeDurability")
	local iDura = iDuraFrames[slot]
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
		iDuraFrames[slot] = iDura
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
	
	if iDuraState == true then
		iDura:Show()
	else
		iDura:Hide()
	end
end

function ns.makeMod(frame, slot, side)
	--print("in makeMod")
	local foundGems, numSockets, isEnchanted, canEnchant
	local iMod   = {}
	iMod = iModFrames[slot]
	local iLevel = ns.fetchIlvl(slot, "player")
	--print("Slot: " .. slot .. ", iLvL: " .. iLevel)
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

	foundGems = ns.fetchGem(slot)
	numSockets = ns.fetchSocketCount(slot)
	canEnchant, isEnchanted = ns.getEnchantStatus(slot, iLevel)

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
		
	iModFrames[slot] = iMod
		
	iMod:Show()
end

function ns.iDuraToggle(state)
--[[	if iDuraState == false then
		print("iDuraState = false.")
	elseif iDuraState == true then
		print("iDuraState = true.")
	end]]
	for k, v in pairs(iDuraFrames) do
		if state == true then
			v:Show()
		elseif state == false then
			v:Hide()
		end
	end
end
