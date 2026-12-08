-- Title: iLvLr
-- Author: JerichoHM, LownIgnitus
-- Desc: Item level goals for the Modern style's goal rings

local addonName, ns = ...

-- Positions in GetLFGDungeonInfo's returns, as named by Blizzard's
-- LFG_RETURN_VALUES (LFGFrame.lua).
local EXPANSION = 9
local DIFFICULTY = 12
local MIN_GEAR = 20

-- Difficulty IDs (DifficultyUtil.ID in Blizzard's DifficultyUtil_Base.lua).
local NORMAL_DUNGEON = 1
local HEROIC_DUNGEON = 2

-- The highest item level requirement among the current expansion's
-- group finder entries, optionally of one difficulty. No API says which
-- season an entry belongs to, so the highest is taken as the current
-- season's: this assumes each season raises it (Season 1 Raid Finder wings
-- ask 220 to 240, Season 2's ask 273). Returns 0 if nothing matches, for
-- example before the group finder's lists have loaded.
local function highestRequirement(count, getEntry, difficulty)
	local expansion = GetExpansionLevel()
	local highest = 0
	for i = 1, count do
		local id = getEntry(i)
		local info = { GetLFGDungeonInfo(id) }
		if info[EXPANSION] == expansion
			and (difficulty == nil or info[DIFFICULTY] == difficulty) then
			highest = math.max(highest, info[MIN_GEAR] or 0)
		end
	end
	return highest
end

-- The goal rings show at max level only: below it, gear is replaced too
-- often for item level goals to mean much, and the group finder's
-- requirements are for max level content.
function ns.goalsShown()
	return UnitLevel("player") >= GetMaxLevelForPlayerExpansion()
end

-- The three goals in chain order. Each one starts where the one before it
-- ends, so a ring fills only across the item levels between two goals:
--   dungeon: from the normal dungeon requirement to the Heroic one
--   raid:    from Heroic to the current season's Raid Finder requirement
--   season:  from Raid Finder to the season max (hand-kept in Data.lua)
-- A goal whose requirement can't be read is left out and the chain closes
-- over it. Each goal holds its key, a name for the tooltip, the item level
-- it starts from and the one it requires.
function ns.fetchGoals()
	local normal = highestRequirement(GetNumRandomDungeons(), GetLFGRandomDungeonInfo, NORMAL_DUNGEON)
	local candidates = {
		{ key = "dungeon", name = "Heroic dungeons",
			required = highestRequirement(GetNumRandomDungeons(), GetLFGRandomDungeonInfo, HEROIC_DUNGEON) },
		{ key = "raid", name = "Raid Finder",
			required = highestRequirement(GetNumRFDungeons(), GetRFDungeonInfo) },
		{ key = "season", name = "Fully upgraded gear this season",
			required = ns.seasonMaxIlvl },
	}

	local goals = {}
	local from = normal
	for _, goal in ipairs(candidates) do
		if goal.required > from then
			goal.from = from
			goals[#goals + 1] = goal
			from = goal.required
		end
	end
	return goals
end

-- How far the player is toward a goal, from 0 to 1, whether it is met,
-- and the average it was measured with (for the tooltip).
-- Uses the overall average (bags included), GetAverageItemLevel's first
-- return, which Blizzard's own group finder code compares against minGear
-- (QuickJoinToast.lua). The server's own check can't be seen.
function ns.goalProgress(goal)
	local average = GetAverageItemLevel()
	if average >= goal.required then
		return 1, true, average
	end
	local progress = (average - goal.from) / (goal.required - goal.from)
	return math.max(0, progress), false, average
end
