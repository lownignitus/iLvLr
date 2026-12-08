# iLvLr

A World of Warcraft addon that helps you gear a character. It marks each item's level, durability and missing enchants or gems right on the character pane, so you can see at a glance which slot needs work. It does the same on the inspect frame, with the inspected player's average item level beside it.

It has two marker styles: **Legacy**, the original text markers and the default, and **Modern**, with rings, bars and icons, plus goal rings that show your progress toward the next item level requirements.

Built for Midnight (retail, interface 12.1.7).

## Status

This update comes with no promise of more. LownIgnitus is retired from WoW, and JerichoHM, the original author, made this update during a return to the game that may be brief. Bug reports are welcome in [GitHub issues](https://github.com/lownignitus/iLvLr/issues), the one place they are tracked, and will be looked at when time allows, but further releases are not guaranteed.

## What it shows

Pick the style on the options page, or with `/ilvlr legacy` and `/ilvlr modern`.

### Legacy style: character pane

Beside each equipped item:

| Marker | Meaning |
|---|---|
| Item level | White normally. Red when 10 or more below your average item level, green when 10 or more above. |
| Durability | Percent remaining. Green above 25%, yellow from 1% to 25%, red when broken. |
| **E** | Enchant: red when missing, green when present. |
| **G** | Gems: red when a socket is empty, green when every socket is filled. |

### Legacy style: inspect frame

The same item levels and **E**/**G** markers, colored against the inspected player's own average. Durability is not shown, because the game only reports it for your own gear. A side panel on the right edge of the inspect frame shows that player's average item level, styled like the Item Level section of your own character pane.

### Modern style

Beside each equipped item:

| Marker | Meaning |
|---|---|
| Item level ring | The item level inside a colored ring: red when 10 or more below your average, yellow near it, green when 10 or more above. At the season's maximum item level the ring turns light blue and glows: that item is done. Gray when item level colors are off. |
| Durability bar | A bar along the slot, filling with durability remaining: green above 25%, yellow from 1% to 25%, a full red bar when broken. Not shown for items without durability. |
| Enchant icon | Colored when the slot is enchanted, gray when an enchant is missing. Hover for the enchant's name. Only on slots that take an enchant. |
| Gem icons | One per socket: the gem's own icon, or a gray socket when empty. Hover for the gem's tooltip. |

On the inspect frame the rings and icons sit closer to the slots, since durability is not shown there.

When the game's colorblind mode is on (**Options > Accessibility > Colors**), Modern switches to a colorblind-safe palette: vermillion, yellow and sky blue, with reddish purple for done items.

### Goal rings (Modern style)

Small rings in the Item Level section of your character pane show where your gear stands. Hover one for the details.

- **At max level**, three rings, each filling from the goal before it to its own:
  - **Next dungeon** (right): the item level Heroic dungeons require in the group finder.
  - **Next raid** (right): the item level this season's Raid Finder requires.
  - **Season maximum** (left): the season's maximum item level, fully upgraded gear.

  A goal you have reached shows as a full light blue ring.
- **While leveling**, one ring on the left fills toward max level, and its tooltip explains what max level unlocks.

The requirements are read from the game's group finder, so they follow each new season. The season maximum is kept in the addon and updated each season. Turn the goal rings off on the options page or with `/ilvlr goals`.

### Which slots get an E

The game has no way to ask which slots can be enchanted, so iLvLr keeps its own list for the current expansion. In Midnight that is head, shoulders, chest, legs, feet, both rings, the main hand, and the off-hand when it holds a weapon.

Enchant and gem markers (the **E** and **G**, or Modern's icons) appear at every level, so leveling gear (heirlooms, for example) is checked too. Gem markers appear on any item with sockets.

## Options

Open **Options > AddOns > iLvLr**, or type `/ilvlr`. The page lists the version and authors, has checkboxes for the display settings, and repeats the slash commands and marker key.

| Command | Does |
|---|---|
| `/ilvlr` | Opens the options page |
| `/ilvlr legacy` | Switches to the Legacy style (text markers) |
| `/ilvlr modern` | Switches to the Modern style (rings, bars and icons) |
| `/ilvlr durability` | Turns durability on or off |
| `/ilvlr color` | Turns item level colors on or off (`/ilvlr colour` works too) |
| `/ilvlr goals` | Turns the Modern style's goal rings on or off |

Settings are saved per character. Legacy is the default style; durability, colors and goal rings are on by default.

## Install

Install iLvLr from CurseForge with the CurseForge app, or copy the addon folder into `World of Warcraft/_retail_/Interface/AddOns/iLvLr/`.

## Authors

JerichoHM and LownIgnitus.

## For contributors

The addon is plain Lua and XML, with no libraries. Files load in the order listed in `iLvLr.toc` and share one namespace (`local addonName, ns = ...`):

| File | Holds |
|---|---|
| `Data.lua` | Slot list, the season's maximum item level, and the expansion's enchant slots |
| `Settings.lua` | Saved settings, the one-time notice, and slash commands |
| `Options.lua`, `Options.xml` | The options page |
| `InspectPanel.xml` | The inspect side panel template |
| `ItemInfo.lua` | Reads item level, durability, sockets, gems and enchants |
| `Enchants.lua` | Decides whether a slot should show an enchant marker |
| `Goals.lua` | Reads the goal rings' requirements from the group finder |
| `Legacy.lua` | The Legacy style's text markers |
| `Modern.lua` | The Modern style's rings, bars, icons and goal rings |
| `Display.lua` | Redraws the panes with the chosen style, and the inspect side panel |
| `Core.lua` | Events and startup |

When an expansion changes which slots take enchants, update `ns.enchantSlots` and `ns.enchantExpansion` in `Data.lua`. Each season, update `ns.seasonMaxIlvl` there too: the highest item level fully upgraded gear reaches.

Commits follow [Conventional Commits](https://www.conventionalcommits.org/). `release.sh` cuts a release from `master`: it sets the version and date in `iLvLr.toc`, regenerates `CHANGELOG.md` with [git-cliff](https://git-cliff.org/), then tags and pushes. Run `./release.sh` to let git-cliff pick the next version from the commits, or `./release.sh 3.4.0` to set it.
