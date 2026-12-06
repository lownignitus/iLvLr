-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Slot data tables shared by the other files

local addonName, ns = ...

-- Equipped slots iLvLr draws on, in the order they are drawn. Each entry
-- holds the slot name (for the item APIs), the character pane button it is
-- drawn on, and which side of the pane that button sits on (for anchoring).
ns.slots = {
	{ name = "HeadSlot",          button = CharacterHeadSlot,          side = "left" },
	{ name = "NeckSlot",          button = CharacterNeckSlot,          side = "left" },
	{ name = "ShoulderSlot",      button = CharacterShoulderSlot,      side = "left" },
	{ name = "BackSlot",          button = CharacterBackSlot,          side = "left" },
	{ name = "ChestSlot",         button = CharacterChestSlot,         side = "left" },
	{ name = "WristSlot",         button = CharacterWristSlot,         side = "left" },
	{ name = "MainHandSlot",      button = CharacterMainHandSlot,      side = "bottom" },
	{ name = "SecondaryHandSlot", button = CharacterSecondaryHandSlot, side = "bottom" },
	{ name = "HandsSlot",         button = CharacterHandsSlot,         side = "right" },
	{ name = "WaistSlot",         button = CharacterWaistSlot,         side = "right" },
	{ name = "LegsSlot",          button = CharacterLegsSlot,          side = "right" },
	{ name = "FeetSlot",          button = CharacterFeetSlot,          side = "right" },
	{ name = "Finger0Slot",       button = CharacterFinger0Slot,       side = "right" },
	{ name = "Finger1Slot",       button = CharacterFinger1Slot,       side = "right" },
	{ name = "Trinket0Slot",      button = CharacterTrinket0Slot,      side = "right" },
	{ name = "Trinket1Slot",      button = CharacterTrinket1Slot,      side = "right" },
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
