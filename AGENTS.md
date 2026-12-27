# Quartz Agent Instructions

Target environment: **WoW Forever (`1.60.1` build `71619`, TOC `16001`)**, Midnight-compatible secret-values / cast-bar / duration-object APIs.

## Constraints
- **Sync to client**: After editing files in `Quartz/`, always run `/mnt/ssd_2/projects/wowPitBull/sync_quartz.sh` (validates Lua syntax via `luajit -bl` and syncs to WoW `_forever_/Interface/AddOns/Quartz`).
- **SavedVariables**: Never modify WoW `SavedVariables` (`Quartz3DB`) while `Wow.exe` is running.
- **External libs**: `Quartz/libs/` external libraries (Ace3, LibSharedMedia-3.0, LibDualSpec-1.0, LibWindow-1.1, LibClassicCasterino, etc.) are `.gitignore`d.
- **Standards**: Follow Blizzard Midnight Secret Values & Combat Lockdown / Taint rules (see shared reference in `../PitBull4/Docs/STANDARDS.md`).
