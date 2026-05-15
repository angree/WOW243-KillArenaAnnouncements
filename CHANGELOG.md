# Changelog

All notable changes to this project will be documented in this file.

## [1.0.0] - 2026-05-15

Initial release.

- Suppresses `1v1 arena match just ended.` server broadcast spam.
- Suppresses `2v2 arena match just ended.` server broadcast spam.
- Uses `:AddMessage` chat-frame hook to catch the message regardless of
  delivery path (the spam is white-colored and bypasses
  `CHAT_MSG_SYSTEM`-based filters).
- Permissive normalization: color codes, whitespace, trailing period,
  case all ignored.
- `/kaa` slash command for status / list of suppressed strings.
- Zero dependencies. Coexists with `wow243-russiantranslator`.
