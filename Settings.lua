-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Saved settings (load checks and migration) and the /ilvlr command

local addonName, ns = ...

-- The TOC is the only place the version and authors are kept.
local VERSION = C_AddOns.GetAddOnMetadata(addonName, "Version")
local AUTHORS = C_AddOns.GetAddOnMetadata(addonName, "Author")
SLASH_ILVLR1, SLASH_ILVLR2 = '/ilvlr', '/iLvLr'

function ns.iLvLrVariableCheck()
	if iDuraState == nil then
		iDuraState = true
	elseif iDuraState == "enabled" or iDuraState == "disabled" then
		if iDuraState == "enabled" then
			iDuraState = true
		elseif iDuraState == "disabled" then
			iDuraState = false
		end
	else
		-- do nothing
	end

	if iDuraState == false then
		ns.iDuraToggle(iDuraState)
	end

	-- Migrate the old spelling. iColourState stays listed in the TOC so its
	-- saved value still loads here; clearing it stops WoW saving it again.
	if iColorState == nil and iColourState ~= nil then
		iColorState = iColourState
	end
	iColourState = nil

	if iColorState == nil then
		iColorState = true
	elseif iColorState == "enabled" or iColorState == "disabled" then 
		if iColorState == "enabled" then
			iColorState = true
		elseif  iColorState == "disabled" then
			iColorState = false
		end
	else
	-- do nothing
	end

	if iRelicState == nil then
		iRelicState = true
	elseif iRelicState == "enabled" or iRelicState == "disabled" then 
		if iRelicState == "enabled" then
			iRelicState = true
		elseif  iRelicState == "disabled" then
			iRelicState = false
		end
	else
		-- do nothing
	end
end

function SlashCmdList.ILVLR(msg)
	msg = strlower(msg)
	if msg == "durability" then
		if iDuraState == true then
			iDuraState = false
			ns.iDuraToggle(iDuraState)
			print("Durability turned |cffff0000off|r!")
		elseif iDuraState == false then
			iDuraState = true
			ns.iDuraToggle(iDuraState)
			print("Durability turned |cff00ff00on|r!")
		end
	elseif msg == "color" or msg == "colour" then -- "colour" kept for existing users
		if iColorState == true then
			iColorState = false
			print("ilvl color turned |cffff0000off|r!")
		elseif iColorState == false then
			iColorState = true
			print("ilvl color turned |cff00ff00on|r!")
		end
		ns.iLvLrOnItemUpdate()
	else
		print("Thank you for using " .. addonName)
		print("Version: " .. VERSION)
		print("Authors: " .. AUTHORS)
		print("Slash Commands are listed below and start with /iLvLr")
		print("      durability - Disables or Enables the durability tracker")
		print("      color - Disables coloring ilvl by +/- avg")
	end
end
