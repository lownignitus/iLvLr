-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Enchant rules: which equipped slots should carry an enchant

local addonName, ns = ...

-- Decides whether the item in a slot should carry an enchant, and reads it.
-- Returns canEnchant (true or false) and isEnchanted (the enchant ID as read
-- from the link, 0 for none, or nil when the slot cannot be enchanted).
-- Enchants are only expected at max level: below it, no slot is checked.
-- unit is whose gear to check ("player", or an inspected player).
function ns.getEnchantStatus(slot, unit)
	if UnitLevel(unit) < GetMaxLevelForPlayerExpansion() then
		return false, nil
	end
	if not ns.enchantSlots[slot] then
		return false, nil
	end

	-- The off-hand takes a weapon enchant only when it holds a weapon, not a
	-- shield or held item. classID is a number, so this works in any locale.
	if slot == "SecondaryHandSlot" then
		local itemID = GetInventoryItemID(unit, C_PaperDollInfo.GetInventorySlotInfo(slot))
		if not itemID then
			return false, nil
		end
		local _, _, _, _, _, classID = C_Item.GetItemInfoInstant(itemID)
		if classID ~= Enum.ItemClass.Weapon then
			return false, nil
		end
	end

	return true, ns.fetchChant(slot, unit)
end
