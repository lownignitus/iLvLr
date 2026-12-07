# iLvLr

A World of Warcraft addon that helps you gear a character. It writes each item's level, durability and missing enchants or gems right on the character pane, so you can see at a glance which slot needs work. It does the same on the inspect frame, with the inspected player's average item level beside it.

Built for Midnight (retail, interface 12.1.7).

## Status

This update comes with no promise of more. LownIgnitus is retired from WoW, and JerichoHM, the original author, made this update during a return to the game that may be brief. Bug reports are welcome in [GitHub issues](https://github.com/lownignitus/iLvLr/issues), the one place they are tracked, and will be looked at when time allows, but further releases are not guaranteed.

## What it shows

### Character pane

Beside each equipped item:

| Marker | Meaning |
|---|---|
| Item level | White normally. Red when 10 or more below your average item level, green when 10 or more above. |
| Durability | Percent remaining. Green above 25%, yellow from 1% to 25%, red when broken. |
| **E** | Enchant: red when missing, green when present. |
| **G** | Gems: red when a socket is empty, green when every socket is filled. |

### Inspect frame

The same item levels and **E**/**G** markers, colored against the inspected player's own average. Durability is not shown, because the game only reports it for your own gear. A side panel on the right edge of the inspect frame shows that player's average item level, styled like the Item Level section of your own character pane.

### Which slots get an E

The game has no way to ask which slots can be enchanted, so iLvLr keeps its own list for the current expansion. In Midnight that is head, shoulders, chest, legs, feet, both rings, the main hand, and the off-hand when it holds a weapon.

Enchant and gem markers appear at every level, so leveling gear (heirlooms, for example) is checked too. Gem markers appear on any item with sockets.

## Options

Open **Options > AddOns > iLvLr**, or type `/ilvlr`. The page lists the version and authors, has checkboxes for the display settings, and repeats the slash commands and marker key.

| Command | Does |
|---|---|
| `/ilvlr` | Opens the options page |
| `/ilvlr durability` | Turns durability on or off |
| `/ilvlr color` | Turns item level colors on or off (`/ilvlr colour` works too) |

Settings are saved per character. Both are on by default.

## Install

Install iLvLr from CurseForge with the CurseForge app, or copy the addon folder into `World of Warcraft/_retail_/Interface/AddOns/iLvLr/`.

## Authors

JerichoHM and LownIgnitus.

## For contributors

The addon is plain Lua and XML, with no libraries. Files load in the order listed in `iLvLr.toc` and share one namespace (`local addonName, ns = ...`):

| File | Holds |
|---|---|
| `Data.lua` | Slot list and the expansion's enchant slots |
| `Settings.lua` | Saved settings and slash commands |
| `Options.lua`, `Options.xml` | The options page |
| `InspectPanel.xml` | The inspect side panel template |
| `ItemInfo.lua` | Reads item level, durability, sockets, gems and enchants |
| `Enchants.lua` | Decides whether a slot should show an enchant marker |
| `Display.lua` | Draws the markers and the inspect side panel |
| `Core.lua` | Events and startup |

When an expansion changes which slots take enchants, update `ns.enchantSlots` and `ns.enchantExpansion` in `Data.lua`.

Commits follow [Conventional Commits](https://www.conventionalcommits.org/). `release.sh` cuts a release from `master`: it sets the version and date in `iLvLr.toc`, regenerates `CHANGELOG.md` with [git-cliff](https://git-cliff.org/), then tags and pushes. Run `./release.sh` to let git-cliff pick the next version from the commits, or `./release.sh 3.4.0` to set it.
