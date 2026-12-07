# KeySwap

A tiny macOS menu bar app that fixes text typed in the wrong keyboard layout:
`ghbdtn` → `привет`, `руддщ` → `hello`.

Type, press **⌃⌥** (press and release Control and Option together), and the text is retyped in the other layout.

## What the shortcut does

1. **Right after a fix** — undoes it and restores the previous layout.
2. **Text is selected** — converts the selection.
3. **Otherwise** — converts the phrase typed since you last clicked or moved the cursor
   (`ghbdtn. rfr ltkf?` → `привет. как дела?`).

After a fix the system layout switches to the target one, so you can keep typing.

Keys like `. , ; ' [ ]` are letters in the Russian layout (`ю б ж э х ъ`). At the end of a word
KeySwap asks the macOS spelling dictionary which variant is a real word: `k.,k.` → `люблю`, but `ltkf.` → `дела.`.

## Settings

- Any shortcut: modifiers only (⌃⌥, ⇧⌘…) or a key combination (⌥Space).
- Any pair of the keyboard layouts enabled in System Settings.
- Excluded apps: KeySwap ignores all typing there. Password managers are excluded by default.
- Pause for 15 minutes, 1 hour or until relaunch.
- Launch at login.

## Privacy

KeySwap reads your keystrokes, so here is exactly what it does with them:

- The keyboard tap is **listen-only**: KeySwap cannot block or change what you type.
- Typed text lives **only in memory**, at most 300 characters, and is dropped on a click, cursor
  movement, app switch or after 10 seconds of inactivity. It is never written to disk or logs.
- **No network code** at all. No analytics, no updates, no feedback.
- The clipboard is **never** used: text is retyped with synthetic key events,
  and the selection is read through Accessibility.
- macOS hides secure fields (passwords) from keyboard taps.
- No third-party dependencies: only Apple frameworks.

### Permissions

| Permission | Why |
| --- | --- |
| Input Monitoring | Read keystrokes to know what you typed. |
| Accessibility | Retype the text and read the selection. |

## Requirements

macOS 26 or later. Build with Xcode 26+.

## License

MIT — see [LICENSE](LICENSE).
