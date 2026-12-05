-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Slot and spec data tables shared by the other files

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

ns.isEnchantable = {"ShoulderSlot",
					"BackSlot",
					"ChestSlot",
					"MainHandSlot",
					"SecondaryHandSlot",
					"LegsSlot",
					"FeetSlot"
					}

ns.isEnchantableWoD = {"NeckSlot",
							"ShoulderSlot",
							"BackSlot",
							"HandsSlot",
							"MainHandSlot",
							"Finger0Slot",
							"Finger1Slot"
							}

ns.isEnchantableBfA = {"HandsSlot",
							"MainHandSlot",
							"SecondaryHandSlot",
							"Finger0Slot",
							"Finger1Slot"
							}

ns.isEnchantableSL = {"BackSlot",
							"ChestSlot",
							"WristSlot",
							"MainHandSlot",
							"HandsSlot",
							"FeetSlot",
							"Finger0Slot",
							"Finger1Slot"
							}

ns.dualWield = {251, -- Frost DK
					577, -- Havoc
					581, -- Vengeance
					103, -- Feral
					268, -- Brewmaster
					296, -- Windwalker
					259, -- Assassination
					260, -- Outlaw
					261, -- Subtlety
					263, -- Enhancement
					72, -- Fury
					}
