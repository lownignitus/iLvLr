-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Saved settings (iLvLrDB and its defaults), the one-time notice, and the /ilvlr command

local addonName, ns = ...

SLASH_ILVLR1, SLASH_ILVLR2 = '/ilvlr', '/iLvLr'

-- Every setting, with the value a character starts with. A setting added
-- here later is filled in for existing characters on their next login.
-- Options.lua reads these too, for the options panel's defaults.
ns.defaults = {
	durability = true,
	color      = true,
	style      = "legacy", -- marker style: "legacy" (text) or "modern" (icons)
	goals      = true,     -- Modern's goal rings in the Item Level row
}

-- Announces the Modern style once per account: the first time any
-- character logs in with this version. The flag is kept in iLvLrAccountDB,
-- which the TOC saves for the whole account, not per character like
-- iLvLrDB, so later characters don't repeat it. Printed at login rather
-- than at ADDON_LOADED, so it lands in a chat window that is ready.
local function showModernNotice()
	iLvLrAccountDB = iLvLrAccountDB or {}
	if iLvLrAccountDB.modernNoticeShown then
		return
	end
	iLvLrAccountDB.modernNoticeShown = true
	EventUtil.ContinueOnPlayerLogin(function()
		print("|cff00ccffiLvLr:|r New Modern style: item level rings, durability bars, enchant and gem icons, and goal rings for your item level. Type |cffffd100/ilvlr modern|r to try it, or |cffffd100/ilvlr|r for the options.")
	end)
end

-- Runs on ADDON_LOADED, when the client has just loaded iLvLrDB from this
-- character's saved variables (nil on a character that never had it), and
-- iLvLrAccountDB from the account's. Fills in missing settings, makes the
-- table available as ns.db, and shows the one-time notice.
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

	showModernNotice()
end

-- Prints a setting's new state, in green for on and red for off.
local function printToggled(label, on)
	if on then
		print(label .. " turned |cff00ff00on|r!")
	else
		print(label .. " turned |cffff0000off|r!")
	end
end

-- /ilvlr opens the options page. The toggles and the style go through the
-- page's settings, so a change is applied the same way as using the page.
function SlashCmdList.ILVLR(msg)
	msg = strlower(msg)
	if msg == "legacy" or msg == "modern" then
		ns.settings.style:SetValue(msg)
		print("Marker style set to " .. (msg == "legacy" and "Legacy" or "Modern") .. ".")
	elseif msg == "durability" then
		ns.settings.durability:SetValue(not ns.db.durability)
		printToggled("Durability", ns.db.durability)
	elseif msg == "color" or msg == "colour" then -- "colour" kept for existing users
		ns.settings.color:SetValue(not ns.db.color)
		printToggled("ilvl color", ns.db.color)
	elseif msg == "goals" then
		ns.settings.goals:SetValue(not ns.db.goals)
		printToggled("Goal rings", ns.db.goals)
	else
		Settings.OpenToCategory(ns.optionsCategory:GetID())
	end
end
