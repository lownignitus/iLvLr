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

function ns.fetchIlvl(slotName, unit)
	local itemLink = GetInventoryItemLink(unit, C_PaperDollInfo.GetInventorySlotInfo(slotName))
	
	if itemLink ~= nil then
		local effectiveILvl, isPreview, baseILvl = C_Item.GetDetailedItemLevelInfo(itemLink)
		return effectiveILvl
	end
	
	return nil
end

function ns.fetchDura(slotName)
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

function ns.fetchSocketCount(slotName, unit)
	local itemLink = GetInventoryItemLink(unit, C_PaperDollInfo.GetInventorySlotInfo(slotName))

	return C_Item.GetItemNumSockets(itemLink)
end

function ns.fetchGem(slotName, unit)
	local itemLink  = GetInventoryItemLink(unit, C_PaperDollInfo.GetInventorySlotInfo(slotName))
	local foundGems = 0

	for i = 1, C_Item.GetItemNumSockets(itemLink) do
		local gemID = C_Item.GetItemGemID(itemLink, i)
		if gemID and gemID > 0 then
			foundGems = foundGems + 1
		end
	end

	return foundGems
end

-- The gem in each socket of the item in a slot, in socket order: the gem's
-- item ID, or 0 for an empty socket. An item with no sockets gives an
-- empty list.
function ns.fetchGemIDs(slotName, unit)
	local itemLink = GetInventoryItemLink(unit, C_PaperDollInfo.GetInventorySlotInfo(slotName))
	local gemIDs = {}

	for i = 1, C_Item.GetItemNumSockets(itemLink) do
		gemIDs[i] = C_Item.GetItemGemID(itemLink, i) or 0
	end

	return gemIDs
end

-- The link of the gem in one socket of the item in a slot, for showing the
-- gem's own tooltip, or nil when the socket is empty or the item is gone.
function ns.fetchGemLink(slotName, unit, socket)
	local itemLink = GetInventoryItemLink(unit, C_PaperDollInfo.GetInventorySlotInfo(slotName))
	if not itemLink then
		return nil
	end
	local _, gemLink = C_Item.GetItemGem(itemLink, socket)
	return gemLink
end

function ns.fetchChant(slotName, unit)
	local itemLink = GetInventoryItemLink(unit, C_PaperDollInfo.GetInventorySlotInfo(slotName))
	local _, linkOptions = LinkUtil.ExtractLink(itemLink)
	local _, enchantId = strsplit(":", linkOptions)

	if enchantId == nil or enchantId == "" then
		return 0
	else
		return enchantId
	end
end
