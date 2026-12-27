# LuaGuard

Catches the Lua errors of your addons in **WoW Forever** and keeps them, so you can read, search and copy them whenever you want. [Versión en español](README.md)

[Illustrated guide](https://campfire.techmarc.es/luaguard) · [CurseForge](https://www.curseforge.com/wow/addons/luaguard)

## Requirements

World of Warcraft: Forever (Interface 16001). It does not need any other addon.

## Installation

From the CurseForge app, searching for "LuaGuard". By hand: copy the `LuaGuard` folder from the latest [release](https://github.com/warcrafted-server/luaguard/releases) into `World of Warcraft\_forever_\Interface\AddOns\` and restart the game.

## Usage

- **Click its minimap icon** to open and close the window. The red number on the icon is how many errors this session has had.
- **On the left**, the errors, newest first: which addon failed, how long ago and how many times. At the top you can search by text and filter by addon, type (error, blocked action or warning) and session.
- **On the right**, the whole error: the message, when it happened, whether it was in combat and the call stack.
- **Copy** opens the report already selected: Ctrl+C to copy it and Esc to close. It is in English, ready to paste wherever the addon's author takes bug reports. **Copy all** takes the 50 most recent of the ones you are looking at.
- **Protect** keeps an error from being cleaned up on its own. **Delete all** asks first and leaves the protected ones.
- **Send a test error**, shown when there are none, checks that everything works.

The window also opens in combat.

## Settings

In **Esc > Options > AddOns > LuaGuard**, or with the window's "Settings" button: what is captured, notices in chat and on the minimap, how many errors are kept, automatic cleanup by age and size, scale and language. Lua warnings and local variables are off by default.

Errors are saved in `WTF/Account/<ACCOUNT>/SavedVariables/LuaGuard.lua`; the game writes it on reload or logout.

As a shortcut, `/lg` opens the window and `/lg help` shows the other commands.

## Good to know

- It only sees errors that happen after it has loaded.
- A repeated error is not written down again: its counter goes up. If more than 20 different ones appear in one second, the rest are dropped.
- If another addon takes over the error handler, LuaGuard puts itself back at login, after 10 seconds and after a minute.

## Languages

English, Spanish, German, French, Italian, Portuguese, Russian, Korean and Chinese (simplified and traditional). Except English and Spanish, they are machine translations not reviewed by native speakers.

## More

[Changes](CHANGELOG.md) · [To do](TODO.md) · [Suggestions](https://campfire.techmarc.es/ideas/luaguard)

## License

WNCL-1.0 (WarCrafted Non-Commercial License). See [LICENSE](LICENSE).
