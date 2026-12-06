-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Saved settings (iLvLrDB and its defaults) and the /ilvlr command

local addonName, ns = ...

-- The TOC is the only place the version and authors are kept.
local VERSION = C_AddOns.GetAddOnMetadata(addonName, "Version")
local AUTHORS = C_AddOns.GetAddOnMetadata(addonName, "Author")
SLASH_ILVLR1, SLASH_ILVLR2 = '/ilvlr', '/iLvLr'

-- Every setting, with the value a character starts with. A setting added
-- here later is filled in for existing characters on their next login.
-- Options.lua reads these too, for the options panel's defaults.
ns.defaults = {
	durability = true,
	color      = true,
}

-- Runs on ADDON_LOADED, when the client has just loaded iLvLrDB from this
-- character's saved variables (nil on a character that never had it).
-- Fills in missing settings and makes the table available as ns.db.
function ns.iLvLrVariableCheck()
	iLvLrDB = iLvLrDB or {}
	for key, value in pairs(ns.defaults) do
		if iLvLrDB[key] == nil then
			iLvLrDB[key] = value
		end
	end
	ns.db = iLvLrDB

	if ns.db.durability == false then
		ns.iDuraToggle(false)
	end
end

function SlashCmdList.ILVLR(msg)
	msg = strlower(msg)
	if msg == "durability" then
		if ns.db.durability == true then
			ns.db.durability = false
			ns.iDuraToggle(ns.db.durability)
			print("Durability turned |cffff0000off|r!")
		elseif ns.db.durability == false then
			ns.db.durability = true
			ns.iDuraToggle(ns.db.durability)
			print("Durability turned |cff00ff00on|r!")
		end
	elseif msg == "color" or msg == "colour" then -- "colour" kept for existing users
		if ns.db.color == true then
			ns.db.color = false
			print("ilvl color turned |cffff0000off|r!")
		elseif ns.db.color == false then
			ns.db.color = true
			print("ilvl color turned |cff00ff00on|r!")
		end
		ns.updateAll()
	else
		print("Thank you for using " .. addonName)
		print("Version: " .. VERSION)
		print("Authors: " .. AUTHORS)
		print("Slash Commands are listed below and start with /iLvLr")
		print("      durability - Disables or Enables the durability tracker")
		print("      color - Disables coloring ilvl by +/- avg")
	end
end
