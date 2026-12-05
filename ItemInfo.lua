-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Reads item data for equipped slots: item level, durability, sockets, gems, enchants

local addonName, ns = ...

-- The average item level the character pane shows (PaperDollFrame.lua):
-- the equipped average, raised to any minimum item level, rounded down.
function ns.fetchAverageIlvl()
	local _, avgEquipped = GetAverageItemLevel()
	return floor(math.max(C_PaperDollInfo.GetMinItemLevel() or 0, avgEquipped))
end

function ns.fetchProfs()
	local prof1, prof2 = GetProfessions()
	local profs = {prof1, prof2}
	local profIDs = {}
	
	for k, v in pairs(profs) do
		local _,_,_,_,_,_,skillID = GetProfessionInfo(v)
		tinsert(profIDs, skillID)
	end
	
	return profIDs
end

function ns.fetchIlvl(slotName, unit)
	--print("in fetchIlvl")
	--print(slotName)
	local itemLink = GetInventoryItemLink(unit, C_PaperDollInfo.GetInventorySlotInfo(slotName))
	
	if itemLink ~= nil then
		local effectiveILvl, isPreview, baseILvl = C_Item.GetDetailedItemLevelInfo(itemLink)
		--print(effectiveILvl)
		return effectiveILvl
	end
	
	return nil
end

function ns.fetchDura(slotName)
	--print("in fetchDura")
	local slotId, texture = C_PaperDollInfo.GetInventorySlotInfo(slotName)
	if slotId then
		local itemDurability, itemMaxDurability = GetInventoryItemDurability(slotId)
		if itemDurability and itemMaxDurability then
			return itemDurability, itemMaxDurability
		else
			return -1, -1
		end
	end
end

function ns.fetchSocketCount(slotName)
	local itemLink = GetInventoryItemLink("player", C_PaperDollInfo.GetInventorySlotInfo(slotName))

	return C_Item.GetItemNumSockets(itemLink)
end

function ns.fetchGem(slotName)
	local itemLink  = GetInventoryItemLink("player", C_PaperDollInfo.GetInventorySlotInfo(slotName))
	local foundGems = 0

	for i = 1, C_Item.GetItemNumSockets(itemLink) do
		local gemID = C_Item.GetItemGemID(itemLink, i)
		if gemID and gemID > 0 then
			foundGems = foundGems + 1
		end
	end

	return foundGems
end

function ns.fetchChant(slotName)
	local itemLink = GetInventoryItemLink("player", C_PaperDollInfo.GetInventorySlotInfo(slotName))
	local _, linkOptions = LinkUtil.ExtractLink(itemLink)
	local _, enchantId = strsplit(":", linkOptions)

	if enchantId == nil or enchantId == "" then
		return 0
	else
		return enchantId
	end
end
