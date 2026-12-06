-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: The iLvLr page in the game's Options > AddOns panel

local addonName, ns = ...

-- The TOC is the only place the version and authors are kept.
local VERSION = C_AddOns.GetAddOnMetadata(addonName, "Version")
local AUTHORS = C_AddOns.GetAddOnMetadata(addonName, "Author")

-- Mixin for iLvLrOptionsTextTemplate (Options.xml). The Settings list calls
-- Init with the initializer each time it shows the line. XML can only name
-- a global mixin, so this is one of iLvLr's few globals.
iLvLrOptionsTextMixin = {}

function iLvLrOptionsTextMixin:Init(initializer)
	self.Text:SetText(initializer.data.text)
end

local function addHeader(layout, text)
	layout:AddInitializer(CreateSettingsListSectionHeaderInitializer(text))
end

local function addText(layout, text)
	layout:AddInitializer(Settings.CreateElementInitializer("iLvLrOptionsTextTemplate", { text = text }))
end

-- Builds the options page. Runs on ADDON_LOADED after iLvLrVariableCheck,
-- because each checkbox is bound to a key in iLvLrDB, which only exists
-- once the client has loaded the saved variables.
function ns.createOptionsPanel()
	local category, layout = Settings.RegisterVerticalLayoutCategory(addonName)

	addHeader(layout, "Display")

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

	addHeader(layout, "Markers")
	addText(layout, "Item level: red is 10 or more below your average, green 10 or more above")
	addText(layout, "E: enchant, red when missing, green when present")
	addText(layout, "    Shown at max level only, on the slots that take a " .. ns.enchantExpansion .. " enchant")
	addText(layout, "G: gems, red when a socket is empty, green when all are filled")
	addText(layout, "    Shown at any level")

	addHeader(layout, "Slash commands")
	addText(layout, "/ilvlr  opens this page")
	addText(layout, "/ilvlr durability  turns durability on or off")
	addText(layout, "/ilvlr color  turns item level colors on or off")

	addHeader(layout, "About")
	addText(layout, "Version: " .. VERSION)
	addText(layout, "Authors: " .. AUTHORS)

	Settings.RegisterAddOnCategory(category)

	-- Kept for the slash commands, which open this page and change these
	-- settings through it so the checkboxes always match.
	ns.optionsCategory = category
	ns.settings = { durability = durability, color = color }
end
