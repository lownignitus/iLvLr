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

function ns.iLvLrOnLoad()
	--print("in OnLoad")
	for k ,v in pairs(ns.slotDB) do
		--print("k: " .. k .. ", v: " .. v)
		local iLevel = ns.fetchIlvl(v, "player")
		if iLevel then
			ns.makeIlvl(ns.frameDB[k], v)
			ns.makeDurability(ns.frameDB[k], v)
			ns.makeMod(ns.frameDB[k], v)
		end
	end
end

function ns.iLvLrOnItemUpdate()
	--print("in OnItemUpdate")
	for k ,v in pairs(ns.slotDB) do
		local iLevel = ns.fetchIlvl(v, "player")
		if iLevel then
			ns.makeIlvl(ns.frameDB[k], v)
			ns.makeDurability(ns.frameDB[k], v)
			ns.makeMod(ns.frameDB[k], v)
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
	for k ,v in pairs(ns.slotDB) do
		local iLevel = ns.fetchIlvl(v, "player")
		if iLevel then
			ns.makeDurability(ns.frameDB[k], v)
		else
			if iDuraFrames[v] then
				iDuraFrames[v]:Hide()
			end
		end
	end
end

function ns.iLvLrOnModUpdate()
	for k ,v in pairs(ns.slotDB) do
		local iLevel = ns.fetchIlvl(v, "player")
		if iLevel then
			ns.makeMod(ns.frameDB[k], v)
		else
			if iModFrames[v] then
				iModFrames[v]:Hide()
			end
		end
	end
end

function ns.makeIlvl(frame, slotName)
	--print("in makeText")
	-- Use the same average the character pane shows (PaperDollFrame.lua):
	-- the equipped average, raised to any minimum item level, rounded down.
	local _, avgEquipped = GetAverageItemLevel()
	iEqAvg = floor(math.max(C_PaperDollInfo.GetMinItemLevel() or 0, avgEquipped))
	
	local iLvl = iLvlFrames[slotName]

	--print("Slot: " .. slotName .. ", iLevel: " .. iLevel)
	if not iLvl then
		iLvl = CreateFrame("Frame", nil, frame, "BackdropTemplate")
		if frame == CharacterHeadSlot or frame == CharacterNeckSlot or frame == CharacterShoulderSlot or frame == CharacterBackSlot or frame == CharacterChestSlot or frame == CharacterWristSlot or frame == CharacterShirtSlot or frame == CharacterTabardSlot then
			iLvl:SetPoint("CENTER", frame, "CENTER", 38, -1)
		elseif frame == CharacterHandsSlot or frame == CharacterWaistSlot or frame == CharacterLegsSlot or frame == CharacterFeetSlot or frame == CharacterFinger0Slot or frame == CharacterFinger1Slot or frame == CharacterTrinket0Slot or frame == CharacterTrinket1Slot then
			iLvl:SetPoint("CENTER", frame, "CENTER", -38, -1)
		elseif frame == CharacterMainHandSlot or frame == CharacterSecondaryHandSlot then
			iLvl:SetPoint("CENTER", frame, "CENTER", 0, 41)
		end
		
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

function ns.makeDurability(frame, slot)
	--print("in makeDurability")
	local iDura = iDuraFrames[slot]
	if not iDura then
		iDura = CreateFrame("Frame", nil, frame, "BackdropTemplate")
		
		if frame == CharacterHeadSlot or frame == CharacterNeckSlot or frame == CharacterShoulderSlot or frame == CharacterBackSlot or frame == CharacterChestSlot or frame == CharacterWristSlot or frame == CharacterShirtSlot or frame == CharacterTabardSlot then
				iDura:SetPoint("BOTTOM", frame, "BOTTOM", 38, 0)
			elseif frame == CharacterHandsSlot or frame == CharacterWaistSlot or frame == CharacterLegsSlot or frame == CharacterFeetSlot or frame == CharacterFinger0Slot or frame == CharacterFinger1Slot or frame == CharacterTrinket0Slot or frame == CharacterTrinket1Slot then
				iDura:SetPoint("BOTTOM", frame, "BOTTOM", -38, 0)
			elseif frame == CharacterMainHandSlot or frame == CharacterSecondaryHandSlot then
				iDura:SetPoint("BOTTOM", frame, "BOTTOM", 0, 42)
			end
		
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

function ns.makeMod(frame, slot)
	--print("in makeMod")
	local foundGems, numSockets, isEnchanted, canEnchant
	local iMod   = {}
	iMod = iModFrames[slot]
	local iLevel = ns.fetchIlvl(slot, "player")
	--print("Slot: " .. slot .. ", iLvL: " .. iLevel)
	if not iMod then
		iMod = CreateFrame("Frame", nil, frame, "BackdropTemplate")
		
		if frame == CharacterHeadSlot or frame == CharacterNeckSlot or frame == CharacterShoulderSlot or frame == CharacterBackSlot or frame == CharacterChestSlot or frame == CharacterWristSlot or frame == CharacterShirtSlot or frame == CharacterTabardSlot then
				iMod:SetPoint("TOP", frame, "TOP", 38, -3)
			elseif frame == CharacterHandsSlot or frame == CharacterWaistSlot or frame == CharacterLegsSlot or frame == CharacterFeetSlot or frame == CharacterFinger0Slot or frame == CharacterFinger1Slot or frame == CharacterTrinket0Slot or frame == CharacterTrinket1Slot then
				iMod:SetPoint("TOP", frame, "TOP", -38, -3)
			elseif frame == CharacterMainHandSlot or frame == CharacterSecondaryHandSlot then
				iMod:SetPoint("TOP", frame, "TOP", 0, 39)
			end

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
