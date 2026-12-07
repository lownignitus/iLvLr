-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Slot data tables shared by the other files

local addonName, ns = ...

-- Equipped slots iLvLr draws on, in the order they are drawn. Each entry
-- holds the slot name, used for the item APIs and, with a pane's prefix,
-- for its button (CharacterHeadSlot, InspectHeadSlot), and which side of
-- the pane that button sits on (for anchoring).
ns.slots = {
	{ name = "HeadSlot",          side = "left" },
	{ name = "NeckSlot",          side = "left" },
	{ name = "ShoulderSlot",      side = "left" },
	{ name = "BackSlot",          side = "left" },
	{ name = "ChestSlot",         side = "left" },
	{ name = "WristSlot",         side = "left" },
	{ name = "MainHandSlot",      side = "bottom" },
	{ name = "SecondaryHandSlot", side = "bottom" },
	{ name = "HandsSlot",         side = "right" },
	{ name = "WaistSlot",         side = "right" },
	{ name = "LegsSlot",          side = "right" },
	{ name = "FeetSlot",          side = "right" },
	{ name = "Finger0Slot",       side = "right" },
	{ name = "Finger1Slot",       side = "right" },
	{ name = "Trinket0Slot",      side = "right" },
	{ name = "Trinket1Slot",      side = "right" },
}

-- The expansion the enchant slot list below is for. The options page shows
-- it, so update both together.
ns.enchantExpansion = "Midnight"

-- Slots that take a permanent enchant in the current expansion (Midnight).
-- No API reports this, so update the list when an expansion changes it.
-- Legs take armor kits (Leatherworking) or spellthread (Tailoring). The
-- off-hand counts only when it holds a weapon (checked in Enchants.lua).
ns.enchantSlots = {
	HeadSlot          = true,
	ShoulderSlot      = true,
	ChestSlot         = true,
	LegsSlot          = true,
	FeetSlot          = true,
	Finger0Slot       = true,
	Finger1Slot       = true,
	MainHandSlot      = true,
	SecondaryHandSlot = true,
}
