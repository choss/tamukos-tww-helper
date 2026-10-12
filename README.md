# Tamuko's Midnight Helper

A lightweight World of Warcraft addon that collects weekly/seasonal chores and progress into a clean, compact set of progress bars. Built for **Midnight Season 2 (patch 12.1)**, adaptable to other expansions.

This is the Midnight version of Tamuko's TWW Helper; the TWW version is in the git history before the Midnight port. The port to Midnight (new data, API updates and bug fixes) was made by Claude Code and has not been tested in-game yet. Please report anything that looks wrong.

> Disclaimer: This addon (and its documentation) is vibe coded. It’s pragmatic, iterated quickly, and may evolve without ceremony. Expect sharp edges. Use at your own risk and enjoy the vibes.

## Features
- Unified progress UI with module headers and compact bars
- Modules (enable/disable individually):
  - **Event Timers**: Saltheril's Soiree, Stormarion Assault, Abundance, Legends of the Haranir, Void Assaults, Curse Surge and Lair: Nymrissa Wavecaller, with exact times from the game's event schedule (any other scheduled event can be shown too), optional alerts 5 minutes before the start
  - **Bountiful Delves**: read live from the game for all Midnight zones (incl. The Coiled Isle and Vaults of Atal'Utek), coordinates and waypoints
  - **Factions**: Silvermoon Court, Amani Tribe, Hara'ti, The Singularity, Zul'jarra's Forces, Delves: Season 2, Ritual Sites, Preyhunter's Journey and Captain Tokka
  - **Great Vault**: M+, Raid, Delves tiers
  - **Currency**: Mistcrests, PvP, Coffer Keys and Season 2 currencies/items
  - **Weekly Activities**: 17 weeklies, e.g. the Midnight weekly quest (shows which one is active), weekly dungeon, Special Assignments, world bosses, Purging the Vaults, Turn Back the Surge, Void Invasion Showdown
  - **Professions**: Treatise, trainer weekly, knowledge drops and Darkmoon Faire for all 11 professions
  - **Mythic+**: Party/Raid/Guild keystones via libraries, own key fallback, Midnight dungeon abbreviations
  - **Rares**: 103 Midnight rares in 10 zones with weekly reputation tracking, tooltips and waypoints
  - **Character Stats**: secondary and tertiary stats plus durability
- Auto-Visibility: Show/hide the frame based on zone, instances, or resting
- Data-driven configuration in `data.lua`
- Minimal dependencies (LibSharedMedia optional)

## Installation
1. Download or clone this repository.
2. Place the `TamukosMidnightHelper` folder into your WoW `Interface/AddOns/` directory.
3. Launch WoW and enable the addon.

## Screenshots

![Tamuko's Midnight Helper UI (The War Within version)](Images/TWW-Window.png)

## Usage
- Toggle and utilities (defaults):
  - `/tmh toggle` — Show/Hide the frame
  - `/tmh reset` — Reset frame to center
  - `/tmh debug` — Show module status
  - `/tmh test` — Force timer update
  - `/tmh delves` — Delves debug output
  - `/tmh keys` — Mythic+ library status
  - `/tmh waypoint` — Clear delve waypoints
  - `/tmh config` or `/tmhconfig` — Open the settings UI
- Open Settings via Options → AddOns → Tamuko's Midnight Helper.

Note: Slash commands are configurable. See Configuration → Data-Driven below.

## Auto-Visibility
Settings: Options → AddOns → Tamuko's Midnight Helper → Auto Visibility
- Enable Auto Visibility
- Show in <DisplayName> (zones/continent)
- Show Outside <DisplayName> (bypass zone restriction)
- Show in Dungeons/Raids/Delves
- Show While Resting

Behavior: Each enabled "Show ..." option is a place where the frame appears; it shows when any of them applies. Example: with "Show in Quel'Thalas" and "Show in Dungeons/Raids/Delves" enabled, the frame shows in the Midnight zones and inside instances, and hides elsewhere. With none of them enabled the frame always shows.

## Configuration (Data-Driven)
Key configuration lives in `TamukosMidnightHelper/data.lua`:

- Auto-visibility zones (labels/IDs/names):
```lua
TMH.Data.AutoVisibilityZones = {
  displayName = "Quel'Thalas",           -- Shown in the settings UI
  continentIDs = { 2537 },               -- Root continent map IDs
  zoneIDs = { 2395, 2393, 2437, 2413 },  -- Specific zone IDs
  zoneNames = { ["Quel'Thalas"] = true } -- Fallback name matching
}
```

- Slash commands (main + config):
```lua
TMH.Data.SlashCommands = {
  main = { "/tmh", "/tamukosmidnight" },
  config = { "/tmhconfig" }
}
```
These are registered automatically by the addon; change them here to customize your commands. WoW slash commands can't contain spaces; `/tmh config` is handled by the main command.

- Event timers, delve zones, factions, currencies, weekly quests, professions, dungeon abbreviations and rares are all tables in `data.lua`. The IDs were checked against the game's data tables for build 12.1.0.69933.
- Default settings live in `TamukosMidnightHelper/defaults.lua` (module toggles, UI defaults, auto visibility flags).

## Adapting to Other Expansions
This addon is expansion-agnostic via the data layer. To switch to another expansion, update `AutoVisibilityZones` and your data tables.
- See the step-by-step: `ADAPTATION_GUIDE.md`

## Forking / Renaming
Want a standalone addon with a new name and namespace?
- Use the script: `rename-addon.ps1` (renames the folder, TOC, global table, frame names, SavedVariables and slash commands)
- Follow: `FORKING_GUIDE.md` for a complete checklist

## Troubleshooting
- Help text: Running `/tmh` with no parameters prints available commands.
- Nothing prints in chat? Enable debug in settings, or note that slash command output is printed regardless of debug.
- Event timers empty right after login? The game loads the event schedule on demand; the timers fill in a few seconds later.
- Character stats stop updating in combat? Midnight hides stat values from addons while they're restricted; the bars keep the last known values until stats can be read again.
- Mythic+ guild keys not showing? Requires LibKeystone or LibOpenRaid with guildmates broadcasting.
- SavedVariables (per character): `WTF/Account/<Account>/<Realm>/<Character>/SavedVariables/TamukosMidnightHelper.lua`

## Credits & Inspiration
- Inspired by Haldu's WeakAura. This addon began as a native-addon reimplementation of the ideas in the original aura and keeps the same spirit while providing a lightweight, modular codebase.
- Midnight data cross-checked with the game's data tables (wago.tools) and the addons SavedInstances, WeeklyRewards, Midnight-Routine and HandyNotes: Midnight.

## Contributing
PRs and issues welcome. Keep changes minimal, focused, and aligned with the module architecture.

## License & Disclaimer
- License: GNU General Public License v3.0. See [LICENSE](LICENSE).
- Disclaimer: This project and documentation are vibe coded — crafted quickly, iterated often, and occasionally spicy. It may contain imperfections, unconventional choices, or undocumented quirks. Use at your own risk; contributions to improve clarity are encouraged.
