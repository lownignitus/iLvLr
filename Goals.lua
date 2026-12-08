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

-- The level at which Blizzard first shows the Item Level row the rings sit
-- in (MIN_PLAYER_LEVEL_FOR_ITEM_LEVEL_DISPLAY in PaperDollFrame.lua). The
-- max level goal counts from here.
local FIRST_LEVEL = 10

-- Below max level the item level goals mean little: gear is replaced too
-- often, and the group finder's requirements are for max level content.
-- So there is one goal instead, max level itself, which also shows leveling
-- players that the goal rings exist.
local function levelGoal(maxLevel)
	return { key = "level", from = FIRST_LEVEL, required = maxLevel }
end

-- The goals to show. Below max level, only the max level goal. At max
-- level, the three item level goals in chain order. Each one starts where the one before it
-- ends, so a ring fills only across the item levels between two goals:
--   dungeon: from the normal dungeon requirement to the Heroic one
--   raid:    from Heroic to the current season's Raid Finder requirement
--   season:  from Raid Finder to the season max (hand-kept in Data.lua)
-- A goal whose requirement can't be read is left out and the chain closes
-- over it. Each goal holds its key, a name for the tooltip, the item level
-- it starts from and the one it requires, and the name of the goal before
-- it in the chain, if any (the tooltip says a ring starts after it).
function ns.fetchGoals()
	local maxLevel = GetMaxLevelForPlayerExpansion()
	if UnitLevel("player") < maxLevel then
		return { levelGoal(maxLevel) }
	end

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
	local from, previous = normal, nil
	for _, goal in ipairs(candidates) do
		if goal.required > from then
			goal.from, goal.previous = from, previous
			goals[#goals + 1] = goal
			from, previous = goal.required, goal.name
		end
	end
	return goals
end

-- Where the player stands for a goal. For max level: the level plus the
-- share of experience earned into it, so the ring moves between levels.
-- For the item level goals: the overall average (bags included),
-- GetAverageItemLevel's first return, which Blizzard's own group finder
-- code compares against minGear (QuickJoinToast.lua). The server's own
-- check can't be seen.
local function currentValue(goal)
	if goal.key == "level" then
		local level = UnitLevel("player")
		local needed = UnitXPMax("player")
		if needed > 0 then
			return level + UnitXP("player") / needed
		end
		return level
	end
	return GetAverageItemLevel()
end

-- How far the player is toward a goal, from 0 to 1, whether it is met,
-- and the value it was measured with (for the tooltip).
function ns.goalProgress(goal)
	local current = currentValue(goal)
	if current >= goal.required then
		return 1, true, current
	end
	local progress = (current - goal.from) / (goal.required - goal.from)
	return math.max(0, progress), false, current
end
