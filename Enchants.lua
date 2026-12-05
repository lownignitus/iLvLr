-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Enchant rules: which equipped slots should carry an enchant

local addonName, ns = ...

-- Decides whether the item in a slot should carry an enchant, and reads it.
-- Returns canEnchant (true or false) and isEnchanted (the enchant ID as read
-- from the link, 0 for none, or nil when the slot cannot be enchanted).
-- The rules are the pre-Midnight item level bands; step 6 replaces them.
function ns.getEnchantStatus(slot, iLevel)
	local profIDs = ns.fetchProfs() -- 164 Blacksmith, 333 Enchanting, 202 Engineer, 182 Herbalism, 186 Mining, 393 Skining, 197 Tailoring
	local _, englishClass, _ = UnitClass("player")
	local specIndex = C_SpecializationInfo.GetSpecialization()
	local specID = C_SpecializationInfo.GetSpecializationInfo(specIndex) 
	local canEnchant, isEnchanted

	canEnchant = false
	
	if iLevel  ~= "" and iLevel <= 50 then
		for k ,v in pairs(ns.isEnchantable) do
			if v == slot then
				canEnchant = true
				isEnchanted = ns.fetchChant(slot)
			end
		end
	elseif iLevel ~= "" and iLevel > 20 then
		if slot == "SecondaryHandSlot" and iLevel < 151 then
			local offHand = GetInventoryItemID("player", C_PaperDollInfo.GetInventorySlotInfo("SecondaryHandSlot"))
			local _, _,itemRarity, _, _, itemClass, itemSubclass, _, _, _, _ = C_Item.GetItemInfo(offHand)
			if itemClass == "Weapon" or itemRarity == 7 then
				canEnchant = true
				isEnchanted = ns.fetchChant(slot)
			end
			--print(itemClass)
			--print(itemSubclass)
		elseif iLevel > 48 and iLevel < 61 then
			local mainHand = GetInventoryItemID("player", C_PaperDollInfo.GetInventorySlotInfo("MainHandSlot"))
			if mainHand ~= nil then
				local _, _, _, _, _, itemClass, _, _, _, _, _ = C_Item.GetItemInfo(mainHand)
				local _, englishClass, _ = UnitClass("player")
				if slot == "MainHandSlot" or slot == "SecondaryHandSlot" then
					if itemClass == "Weapon" then
						if englishClass == "DEATHKNIGHT" then
							canEnchant = true
							isEnchanted = ns.fetchChant(slot)
						end
					else
						canEnchant = false
					end
				else 
					for k ,v in pairs(ns.isEnchantableWoD) do
						if v == slot then
							canEnchant = true
							isEnchanted = ns.fetchChant(slot)
						end
					end
				end
			end
		elseif iLevel > 60 and iLevel < 141 then
			if slot == "SecondaryHandSlot" then
				local offHand = GetInventoryItemID("player", C_PaperDollInfo.GetInventorySlotInfo("SecondaryHandSlot"))
				-- itemName, itemLink, itemRarity, itemLevel, itemMinLevel, itemType, itemSubType, itemStackCount, itemEquipLoc, itemTexture, itemSellPrice = C_Item.GetItemInfo()
				local _, _, _, _, _, itemType, _, _, _, _, _ = C_Item.GetItemInfo(offHand)
				if offHand ~= nil then
					if itemType == "Weapon" then
						canEnchant = true
						isEnchanted = ns.fetchChant(slot)
					else
						canEnchant = false
					end
				end
			elseif slot == "WristSlot" then
				for k, v in pairs(profIDs) do
					if v == 333 then
						canEnchant = true
						isEnchanted = ns.fetchChant(slot)
					end
				end
			elseif slot == "WaistSlot" then
				for k, v in pairs(profIDs) do
					if v == 202 then
						canEnchant = true
						isEnchanted = ns.fetchChant(slot)
					end
				end
			elseif slot == "BackSlot" then
				for k, v in pairs(profIDs) do
					if v == 197 then
						canEnchant = true
						isEnchanted = ns.fetchChant(slot)
					end
				end
			else
				for k ,v in pairs(ns.isEnchantableBfA) do
					if v == slot then
						canEnchant = true
						isEnchanted = ns.fetchChant(slot)
					end
				end
			end
		elseif iLevel > 140 then
			if slot == "SecondaryHandSlot" then
				for k,v in pairs(ns.dualWield) do
					if v == specID then
						canEnchant = true
						isEnchanted = ns.fetchChant(slot)
					end
				end
			elseif slot == "HandsSlot" then				
				canEnchant = false
				if englishClass == "DEATHKNIGHT" or englishClass == "WARRIOR" or englishClass == "PALADIN" then
					canEnchant = true
					isEnchanted = ns.fetchChant(slot)
				end
				for k,v in pairs(profIDs) do
					if v == 182 or v == 186 or v == 393 then --182 Herbalism, 186 Mining, 393 Skining
						canEnchant = true
						isEnchanted = ns.fetchChant(slot)
					end
				end
			else
				for k,v in pairs(ns.isEnchantableSL) do
					if v == slot then
						canEnchant = true
						isEnchanted = ns.fetchChant(slot)
					end
				end
			end
		else  
			for k ,v in pairs(ns.isEnchantable) do
				if v == slot then
					canEnchant = true
					isEnchanted = ns.fetchChant(slot)
				end
			end
		end
	end

	return canEnchant, isEnchanted
end
