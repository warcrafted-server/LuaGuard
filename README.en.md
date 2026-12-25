# LuaGuard

Captures Lua errors and keeps them in saved variables. Browse, search and copy them in-game, filter by addon, and clean up old ones manually or automatically by age or size. Rich settings panel.

Addon exclusive to **WoW Forever**. Author: WarCrafted. [Versión en español](README.md)

## Installation

Get it from CurseForge, or copy the `LuaGuard` folder from the latest [release](https://github.com/warcrafted-server/luaguard/releases) into `World of Warcraft/_classic_/Interface/AddOns/`.

## Usage

- Click the LuaGuard minimap icon to open and close the window. The icon shows how many errors this session has had.
- **Send a test error**, at the bottom left while there are no errors, checks that everything works.
- The **Errors** tab lists what was captured, newest first, split into "This session" and "Previous sessions". You can search by text and filter by addon, type (error, blocked action, warning) and session.
- Each error shows its message, call stack, local variables (if enabled), how many times it repeated, when it first and last happened and whether it was in combat.
- **Copy** opens a box with the full report already selected: press `Ctrl+C` and close with `Esc`. **Copy all** copies the 50 most recent of the current filter. The report is in English so it can be pasted into another addon's issue tracker.
- **Protect** marks an error so it is never deleted automatically; **Delete** removes it; **Delete all** (asks for confirmation) keeps only protected ones; **Clean now** applies the cleanup rules.
- The cog opens the settings.

### Commands (optional)

`/lg` (opens and closes the window), `/lg list [n]` (latest errors in chat), `/lg clean`, `/lg clear`, `/lg test` (throws a test error), `/lg settings`, `/lg version`, `/lg diag`, `/lg minimap`, `/lg reset`, `/lg help`.

## Settings

- **Capture**: turn capture on, blocked actions (taint), Lua warnings, save local variables, and keep or hide the game's own error popup.
- **Notifications**: a chat line for each new error (at most 3 every 10 seconds) and a counter on the minimap button.
- **Storage**: maximum stored errors (a hard limit that is always enforced).
- **Cleanup**: automatic at login and whenever an error is saved, by age (days) and by size (KB). Holding Shift makes the `-`/`+` buttons step ×10. Protected entries are never deleted. Shows how much is stored and the last cleanup.
- **General**: window scale, minimap button, language and reset positions.

## Where it is stored

In `WTF/Account/<ACCOUNT>/SavedVariables/LuaGuard.lua` (the `LuaGuardDB.errors` table). The game only writes that file on `/reload` or logout. The size LuaGuard shows is an estimate.

## Limitations

- Only errors that happen after LuaGuard has loaded are captured: those from addons that load earlier in the same login go to the default handler.
- If another addon replaces the error handler later without chaining the previous one, LuaGuard puts itself back in place on login and again 10 and 60 seconds later.
- A repeated error does not create a new entry: its counter goes up. If more than 20 different ones appear per second, the rest are dropped.

## Languages

enUS, enGB, esES, esMX, deDE, frFR, itIT, ptBR, ruRU, koKR, zhCN and zhTW. Translations other than English and Spanish are AI-made and have not been reviewed by native speakers; if you spot a mistake, please open an issue.

## Screenshots

<!-- Add the screenshots from docs/img here, with the version number in the file name. -->

## Changes

See the [CHANGELOG](CHANGELOG.md).

## License

WNCL-1.0 (WarCrafted Non-Commercial License). See [LICENSE](LICENSE).
