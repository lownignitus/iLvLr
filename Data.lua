-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Slot and spec data tables shared by the other files

local addonName, ns = ...

ns.frameDB = {CharacterHeadSlot,
					CharacterNeckSlot,
					CharacterShoulderSlot,
					CharacterBackSlot,
					CharacterChestSlot,
					CharacterWristSlot,
					CharacterMainHandSlot,
					CharacterSecondaryHandSlot,
					CharacterHandsSlot,
					CharacterWaistSlot,
					CharacterLegsSlot,
					CharacterFeetSlot,
					CharacterFinger0Slot,
					CharacterFinger1Slot,
					CharacterTrinket0Slot,
					CharacterTrinket1Slot
				}

ns.slotDB = {"HeadSlot",
					"NeckSlot",
					"ShoulderSlot",
					"BackSlot",
					"ChestSlot",
					"WristSlot",
					"MainHandSlot",
					"SecondaryHandSlot",
					"HandsSlot",
					"WaistSlot",
					"LegsSlot",
					"FeetSlot",
					"Finger0Slot",
					"Finger1Slot",
					"Trinket0Slot",
					"Trinket1Slot"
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
