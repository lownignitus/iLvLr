-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: The iLvLr page in the game's Options > AddOns panel

local addonName, ns = ...

-- Builds the options page. Runs on ADDON_LOADED after iLvLrVariableCheck,
-- because each checkbox is bound to a key in iLvLrDB, which only exists
-- once the client has loaded the saved variables.
function ns.createOptionsPanel()
	local category = Settings.RegisterVerticalLayoutCategory(addonName)

	-- An addon setting reads and writes ns.db[key] directly; the callback
	-- applies the change to the pane, like the matching slash command.
	local durability = Settings.RegisterAddOnSetting(category, "iLvLr_durability", "durability",
		ns.db, Settings.VarType.Boolean, "Show durability", ns.defaults.durability)
	durability:SetValueChangedCallback(function(_, value)
		ns.iDuraToggle(value)
	end)
	Settings.CreateCheckbox(category, durability,
		"Show each item's durability percentage on the character pane.")

	local color = Settings.RegisterAddOnSetting(category, "iLvLr_color", "color",
		ns.db, Settings.VarType.Boolean, "Color item levels", ns.defaults.color)
	color:SetValueChangedCallback(function()
		ns.updateAll()
	end)
	Settings.CreateCheckbox(category, color,
		"Show item levels 10 or more below your average item level in red, and 10 or more above it in green.")

	Settings.RegisterAddOnCategory(category)
end
