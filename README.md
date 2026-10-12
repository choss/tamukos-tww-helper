# Tamuko's Midnight Helper

A lightweight World of Warcraft addon that collects weekly/seasonal chores and progress into a clean, compact set of progress bars. Built for The War Within, adaptable to other expansions.

> Disclaimer: This addon (and its documentation) is vibe coded. It’s pragmatic, iterated quickly, and may evolve without ceremony. Expect sharp edges. Use at your own risk and enjoy the vibes.

## Features
- Unified progress UI with module headers and compact bars
- Modules (enable/disable individually):
  - Timers: Beledar's Shadow, Theater Troupe
  - Bountiful Delves: 15 delves across TWW zones, waypoints
  - Factions: 8 TWW major/minor factions with renown progress
  - Great Vault: M+, Raid, Delves tiers
  - Currency: Crests, PvP sets, individual items/currencies
  - Weekly Quests: 10+ weekly activities
  - Professions: 11 professions × 6 activity types (chest, treatise, etc.)
  - Mythic+: Party/Raid/Guild keystones via libraries, own key fallback
  - Rares: 60+ rares with tooltips and waypoints
  - Character Stats: 30+ stats grouped by category
- Auto-Visibility: Show/hide the frame based on zone, instances, or resting
- Data-driven configuration for zones and slash commands
- Minimal dependencies (LibSharedMedia optional)

## Installation
1. Download or clone this repository.
2. Place the `TamukosMidnightHelper` folder into your WoW `Interface/AddOns/` directory.
3. Launch WoW and enable the addon.

## Screenshots

![Tamuko's Midnight Helper UI](Images/TWW-Window.png)

## Usage
- Toggle and utilities (defaults):
  - `/tmh toggle` — Show/Hide the frame
  - `/tmh reset` — Reset frame to center
  - `/tmh debug` — Show module status
  - `/tmh test` — Force timer update
  - `/tmh delves` — Delves debug output
  - `/tmh keys` — Mythic+ library status
  - `/tmh waypoint` — Clear delve waypoints
  - `/tmh config` — Open the settings UI
- Open Settings via Interface → AddOns → Tamuko's Midnight Helper.

Note: Slash commands are configurable. See Configuration → Data-Driven below.

## Auto-Visibility
Settings: Interface → AddOns → Tamuko's Midnight Helper → Auto Visibility
- Enable Auto Visibility
- Show in <DisplayName> (zones/continent)
- Show Outside <DisplayName> (bypass zone restriction)
- Show in Dungeons/Raids/Delves
- Show While Resting

Behavior: All enabled toggles act as requirements. Example: If "Show in Dungeons/Raids/Delves" is enabled, the UI shows only inside instances, even if you also allow showing outside tracked zones.

## Configuration (Data-Driven)
Key configuration lives in `TamukosMidnightHelper/data.lua`:

- Auto-visibility zones (labels/IDs/names):
```lua
TMH.Data.AutoVisibilityZones = {
  displayName = "Khaz Algar",     -- Shown in the settings UI
  continentIDs = { 2274 },         -- Root continent map IDs
  zoneIDs = { 2248, 2214, 2215 },  -- Specific zone IDs
  zoneNames = { ["Khaz Algar"] = true } -- Fallback name matching
}
```

- Slash commands (main + config):
```lua
TMH.Data.SlashCommands = {
  main = { "/tmh", "/tamukosmidnight" },
  config = { "/tmhconfig", "/tmh config" }
}
```
These are registered automatically by the addon; change them here to customize your commands.

- Default settings live in `TamukosMidnightHelper/defaults.lua` (module toggles, UI defaults, auto visibility flags).

## Adapting to Other Expansions
This addon is expansion-agnostic via the data layer. To switch from TWW to another expansion (e.g., Dragonflight), update `AutoVisibilityZones` and your data tables.
- See the step-by-step: `ADAPTATION_GUIDE.md`

## Forking / Renaming
Want a standalone addon with a new name and namespace?
- Use the script: `rename-addon.ps1`
- Follow: `FORKING_GUIDE.md` for a complete checklist (TOC, SavedVariables, namespace, slash commands in data.lua)

## Troubleshooting
- Help text: Running `/tmh` with no parameters prints available commands.
- Nothing prints in chat? Enable debug in settings, or note that user-facing help is printed regardless of debug.
- Auto-visibility doesn’t show in Dornogal? Zone detection uses IDs and a parent-chain; Dornogal (2339) is included by default.
- Mythic+ guild keys not showing? Requires LibKeystone or LibOpenRaid with guildmates broadcasting.
- SavedVariables: `WTF/Account/<Account>/SavedVariables/TamukosMidnightHelper.lua`

## Credits & Inspiration
- Inspired by Haldu's WeakAura. This addon began as a native-addon reimplementation of the ideas in the original aura and keeps the same spirit while providing a lightweight, modular codebase.

## Contributing
PRs and issues welcome. Keep changes minimal, focused, and aligned with the module architecture.

## License & Disclaimer
- License: GNU General Public License v3.0. See [LICENSE](LICENSE).
- Disclaimer: This project and documentation are vibe coded — crafted quickly, iterated often, and occasionally spicy. It may contain imperfections, unconventional choices, or undocumented quirks. Use at your own risk; contributions to improve clarity are encouraged.
