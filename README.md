# Kill Arena Announcements

A minimal, single-purpose addon for **World of Warcraft 2.4.3** (The Burning Crusade, build 8606) that suppresses the server-broadcast `1v1 arena match just ended.` and `2v2 arena match just ended.` chat spam.

![version](https://img.shields.io/badge/version-1.0.0-blue)
![interface](https://img.shields.io/badge/interface-20400-orange)
![license](https://img.shields.io/badge/license-MIT-green)

## What it does

Many Russian / private TBC servers (notably Moonwell x5) broadcast a chat message every couple of minutes whenever any arena queue completes — `1v1 arena match just ended.` and `2v2 arena match just ended.` This addon removes those two specific messages from chat. Nothing else.

## Why it's non-trivial

The message is **white-colored**, not yellow, which means it does NOT go through `CHAT_MSG_SYSTEM` — so it's not filterable via the usual `ChatFrame_AddMessageEventFilter("CHAT_MSG_SYSTEM", ...)` path. It might be delivered through a non-standard event, or even added directly to chat frames by a server-side addon, bypassing event filters entirely.

The fix: hook each chat frame's `:AddMessage` method directly. Every call to display a chat message passes through our wrapper. If the normalized text matches our hardcoded suppression list, the call is dropped before the message reaches the rendering layer. This catches the spam regardless of which event (or no event) delivered it.

## Installation

1. Download `wow243-killarenaannouncements-v1.0.0.zip` from the [Releases page](../../releases).
2. Extract. You should end up with a folder `KillArenaAnnouncements/` containing `KillArenaAnnouncements.toc` and `Core.lua`.
3. Copy that folder into `<WoW 2.4.3 install>\Interface\AddOns\`.
4. Launch the game. At the character-select screen, click **AddOns** and make sure *Kill Arena Announcements* is enabled.

## Slash commands

| Command | Effect |
|---------|--------|
| `/kaa` | show status (hooked frames + suppressed count this session) |
| `/kaa list` | list suppressed strings |
| `/kaa help` | help |

## Compatibility

- **Zero dependencies.** No required addons.
- **Coexists** with [wow243-russiantranslator](https://github.com/angree/wow243-russiantranslator) (which also hooks `AddMessage` for its own 1v1 suppression — the hooks chain safely, each adding a filter on top of the previous).
- Works on any TBC 2.4.3 / build 8606 client (private or restored official).

## Currently suppressed

- `1v1 arena match just ended`
- `2v2 arena match just ended`

Normalization is permissive (strips color codes, trims whitespace, drops trailing period, lowercases) so all common variants (with/without trailing dot, with/without color wrapping) match the same canonical entry.

Want to add more? It's a one-line addition to the `SUPPRESS_EXACT` table in `Core.lua`. PRs welcome with screenshots of repetitive server-broadcast messages from your realm.

## License

[MIT](LICENSE) © 2026 Grzegorz Korycki.
