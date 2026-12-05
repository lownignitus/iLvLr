-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Startup and event handling; loaded last so every other file is ready

-- WoW passes every file listed in the TOC the addon's folder name and one
-- private table (ns) shared by all of those files.
local addonName, ns = ...

ns.f = CreateFrame("Frame", nil, CharacterFrame, "BackdropTemplate")
ns.f:SetScript("OnShow", function(self)
	--print("ILvLrOnLoad call @showpaperdoll")
	ns.iLvLrOnLoad()
end)
				
function ns.iLvLrMain()
	ns.eventFrame = CreateFrame("Frame")
	ns.eventFrame:RegisterEvent("ADDON_LOADED")
	ns.eventFrame:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
	ns.eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
	ns.eventFrame:RegisterEvent("SOCKET_INFO_UPDATE")
	ns.eventFrame:RegisterEvent("ITEM_UPGRADE_MASTER_UPDATE")
	ns.eventFrame:SetScript("OnEvent", ns.iLvLrOnEvent)
end

--Thanks to John454ss for code help
function ns.iLvLrOnEvent(self, event, what)
	if event == "ADDON_LOADED" then
		if what == addonName then
			ns.eventFrame:UnregisterEvent("ADDON_LOADED")
			ns.iLvLrVariableCheck()
		end
	elseif event == "PLAYER_EQUIPMENT_CHANGED" then
		ns.eventFrame:UnregisterEvent("PLAYER_EQUIPMENT_CHANGED")
		ns.eventFrame:RegisterEvent("BAG_UPDATE_DELAYED")
	elseif event == "BAG_UPDATE_DELAYED" then
		ns.eventFrame:UnregisterEvent("BAG_UPDATE_DELAYED")
		if not InCombatLockdown() then
			--print("Equipment Update")
			ns.iLvLrOnItemUpdate()
			ns.iLvLrOnDuraUpdate()
			ns.iLvLrOnModUpdate()
			ns.eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
		else
			ns.eventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
		end
	elseif event == "PLAYER_REGEN_ENABLED" then
		--print("Equipment Update")
		ns.eventFrame:UnregisterEvent("PLAYER_REGEN_ENABLED")
		ns.iLvLrOnItemUpdate()
		ns.iLvLrOnModUpdate()
		ns.eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
	elseif event == "SOCKET_INFO_UPDATE" or event == "ITEM_UPGRADE_MASTER_UPDATE" then
		--print("Gem Change/Upgrade Update")
		ns.iLvLrOnItemUpdate()
		ns.iLvLrOnModUpdate()
	elseif event == "UPDATE_INVENTORY_DURABILITY" then
		--print("Durability Update")
		ns.iLvLrOnDuraUpdate()
	end
end

ns.iLvLrMain()