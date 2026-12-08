-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Redraws the character and inspect panes and the inspect side panel; each marker style draws its own markers

local addonName, ns = ...

-- The panes iLvLr draws on. Each has the unit whose gear it shows, the
-- prefix of its slot button names (CharacterHeadSlot, InspectHeadSlot), and
-- whether it shows durability (only readable for the player). Each marker
-- style keeps the markers it has created on a pane under its own key.
-- The inspect pane's unit is set each time an inspect is drawn.
local panes = {
	character = { unit = "player", prefix = "Character", showDurability = true },
	inspect   = { unit = nil,      prefix = "Inspect",   showDurability = false },
}

-- The marker style the player picked (iLvLrDB.style), or Legacy if the
-- saved name is not a known style.
local function activeRenderer()
	return ns.renderers[ns.db.style] or ns.renderers.legacy
end

-- Hides one slot's markers in every style but active (all styles when
-- active is nil), so switching style takes the old style's markers away.
local function hideOtherStyles(pane, slotName, active)
	for _, renderer in pairs(ns.renderers) do
		if renderer ~= active then
			renderer.hideSlot(pane, slotName)
		end
	end
end

-- Redraws every marker on every slot of a pane, with item levels colored
-- against avgIlvl, and hides the markers of empty slots. Slot buttons are
-- looked up by name here, because the inspect pane's buttons only exist
-- once Blizzard has loaded its inspect UI.
local function updatePane(pane, avgIlvl)
	local renderer = activeRenderer()
	for _, slot in ipairs(ns.slots) do
		local button = _G[pane.prefix .. slot.name]
		local iLevel = ns.fetchIlvl(slot.name, pane.unit)
		hideOtherStyles(pane, slot.name, renderer)
		if iLevel then
			renderer.drawSlot(pane, button, slot, iLevel, avgIlvl)
		else
			renderer.hideSlot(pane, slot.name)
		end
	end
end

-- Draws the goal rings when the active style has them (Modern) and the
-- goal rings setting is on, and hides them otherwise, so switching style or
-- the setting takes them away. Which goals show depends on level (see
-- fetchGoals); below level 10 Blizzard hides the row they sit in. Only the character pane has goals: another
-- player's group finder requirements can't be read.
local function updateGoals(active)
	local shown = ns.db.goals
	for _, renderer in pairs(ns.renderers) do
		if renderer.drawGoals then
			if renderer == active and shown then
				renderer.drawGoals()
			else
				renderer.hideGoals()
			end
		end
	end
end

-- Redraws the character pane.
function ns.updateAll()
	updatePane(panes.character, ns.fetchAverageIlvl())
	updateGoals(activeRenderer())
end

-- The side panel showing the inspected player's average item level, made
-- by createInspectPanel once Blizzard's inspect UI has loaded.
local inspectPanel

-- Gap between the inspect frame's right edge and the side panel.
local INSPECT_PANEL_GAP = 2

-- Blizzard places windows side by side using each window's width, which for
-- the inspect frame does not include the side panel, so a window opened
-- next to it (the character pane) would cover the panel. While the panel is
-- shown, count it as extra width of the inspect frame, then have Blizzard
-- reposition the open windows. This is how Blizzard's own world map makes
-- room for its quest log (QuestLogOwnerMixin:SetQuestLogPanelShown).
local function reserveInspectPanelSpace(width)
	SetUIPanelAttribute(InspectFrame, "extraWidth", width)
	if InspectFrame:IsShown() then
		UpdateUIPanelPositions(InspectFrame)
	end
end

-- Creates the inspect side panel from iLvLrInspectPanelTemplate, attached to
-- the inspect frame's right edge. Its parent is the inspect frame's Character
-- tab, so Blizzard hides it along with that tab on the PvP and Guild tabs.
function ns.createInspectPanel()
	inspectPanel = CreateFrame("Frame", nil, InspectPaperDollFrame, "iLvLrInspectPanelTemplate")
	inspectPanel:SetPoint("TOPLEFT", InspectFrame, "TOPRIGHT", INSPECT_PANEL_GAP, 0)
	inspectPanel:Hide()
	inspectPanel:SetScript("OnShow", function(self)
		reserveInspectPanelSpace(self:GetWidth() + INSPECT_PANEL_GAP)
	end)
	inspectPanel:SetScript("OnHide", function()
		reserveInspectPanelSpace(0)
	end)
end

-- Redraws the inspect pane for unit, with item levels colored against that
-- player's own average, rounded down like the character pane's, and shows
-- that average in the side panel.
function ns.updateInspect(unit)
	local pane = panes.inspect
	local avgIlvl = floor(C_PaperDollInfo.GetInspectItemLevel(unit))
	pane.unit = unit
	updatePane(pane, avgIlvl)
	if inspectPanel then
		inspectPanel.ItemLevel.Value:SetText(avgIlvl)
		inspectPanel:Show()
	end
end

-- Hides every inspect marker, in every style, and the side panel, so the
-- last player's values are not shown for the next one before their data
-- arrives.
function ns.hideInspect()
	for _, slot in ipairs(ns.slots) do
		hideOtherStyles(panes.inspect, slot.name, nil)
	end
	if inspectPanel then
		inspectPanel:Hide()
	end
end

-- Redraws only the character pane's durability markers. Durability changes
-- on its own (damage, repairs), so this skips the full pass for them.
function ns.updateDurability()
	local pane = panes.character
	local renderer = activeRenderer()
	for _, slot in ipairs(ns.slots) do
		if ns.fetchIlvl(slot.name, pane.unit) then
			renderer.drawDurability(pane, _G[pane.prefix .. slot.name], slot)
		else
			renderer.hideDurability(pane, slot.name)
		end
	end
end

-- Shows or hides the durability markers. Only the character pane has them.
function ns.iDuraToggle(state)
	activeRenderer().setDurabilityShown(panes.character, state)
end
