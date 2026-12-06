-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Startup and event handling; loaded last so every other file is ready

-- WoW passes every file listed in the TOC the addon's folder name and one
-- private table (ns) shared by all of those files.
local addonName, ns = ...

ns.f = CreateFrame("Frame", nil, CharacterFrame, "BackdropTemplate")
ns.f:SetScript("OnShow", function(self)
	ns.updateAll()
end)
				
function ns.iLvLrMain()
	ns.eventFrame = CreateFrame("Frame")
	ns.eventFrame:RegisterEvent("ADDON_LOADED")
	ns.eventFrame:RegisterEvent("UPDATE_INVENTORY_DURABILITY")
	ns.eventFrame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
	ns.eventFrame:RegisterEvent("SOCKET_INFO_UPDATE")
	ns.eventFrame:RegisterEvent("ITEM_UPGRADE_MASTER_UPDATE")
	ns.eventFrame:RegisterEvent("PLAYER_AVG_ITEM_LEVEL_UPDATE")
	ns.eventFrame:RegisterEvent("ENCHANT_SPELL_COMPLETED")
	ns.eventFrame:SetScript("OnEvent", ns.iLvLrOnEvent)
end

-- Several of the events below can fire in the same frame for one gear
-- change, in no fixed order. Instead of redrawing on each, queue one
-- redraw for the next frame, after all of them have arrived. Blizzard's
-- character pane does the same (PaperDollFrame_QueuedUpdate).
local redrawQueued = false
local function queueRedraw()
	if redrawQueued then
		return
	end
	redrawQueued = true
	C_Timer.After(0, function()
		redrawQueued = false
		ns.updateAll()
	end)
end

--Thanks to John454ss for code help
function ns.iLvLrOnEvent(self, event, what)
	if event == "ADDON_LOADED" then
		if what == addonName then
			ns.eventFrame:UnregisterEvent("ADDON_LOADED")
			ns.iLvLrVariableCheck()
			ns.createOptionsPanel()
		end
	elseif event == "PLAYER_EQUIPMENT_CHANGED"
		or event == "PLAYER_AVG_ITEM_LEVEL_UPDATE"
		or event == "SOCKET_INFO_UPDATE"
		or event == "ITEM_UPGRADE_MASTER_UPDATE"
		or event == "ENCHANT_SPELL_COMPLETED" then
		queueRedraw()
	elseif event == "UPDATE_INVENTORY_DURABILITY" then
		ns.updateDurability()
	end
end

ns.iLvLrMain()