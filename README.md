# Pocket Codex

An addon for the Hour of Twilight server (WoW 3.3.5a) that lets you read the Codex of Legends anywhere, in a small text-only window.

## Install

1. Download `PocketCodex.zip` from the [latest release](https://github.com/cogarg/PocketCodex/releases/latest).
2. Extract it into your game's `Interface/AddOns` folder. It creates a `PocketCodex` folder there.
3. Restart the game and make sure Pocket Codex is ticked under **AddOns** on the character screen.

## Use

Click the Codex of Legends in the world once. The server only sends its contents at that moment, so the addon saves a copy to show you later. Click the book again whenever you want to update that copy. It is saved per realm and shared by all your characters there.

- **Minimap button:** click to open or close the codex, drag to move the button.
- `/codex` opens or closes the codex.
- `/codex minimap` shows or hides the minimap button.

The search box looks through names, slots, types, stats and effects. Put `-` before a word to leave out matches. The filters below it work like the ones in the game's own codex.

## Release a new version

Change `## Version:` in `PocketCodex.toc`, commit, then push a matching tag such as `v1.5`. GitHub builds the zip and publishes the release.
