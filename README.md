<p align="center">
  <img src="Artwork/AppIcon.png" width="160" alt="KeySwap icon">
</p>

<h1 align="center">KeySwap</h1>

<p align="center">
  <b>Wrong layout. Right words.</b><br>
  Type <code>ghbdtn</code>, press <b>⌃⌥</b>, get <code>привет</code>.
</p>

---

## Get the highlights.

- **One shortcut fixes it.** Press and release Control and Option together, and the text is retyped in the other layout.
- **Changed your mind? Press again.** The fix is undone and your layout comes back.
- **Works on whole phrases.** `ghbdtn. rfr ltkf?` becomes `привет. как дела?` in one go.
- **Your words never leave your Mac.** No network code, no clipboard, no logs.
- **Lives in the menu bar.** Or out of sight entirely.

## Typing

### Type first. Fix later.

You don’t have to watch the language indicator anymore. Just type. When the words come out as `ghbdtn`, press ⌃⌥ and KeySwap retypes them in the right layout. Then it switches the system layout for you, so you can keep going.

### One shortcut. Three moves.

- **Right after a fix**, it undoes it and restores your previous layout.
- **With text selected**, it converts the selection.
- **Otherwise**, it converts everything you typed since you last clicked or moved the cursor.

### Punctuation that knows its place.

In the Russian layout, keys like `. , ; ' [ ]` are letters: `ю б ж э х ъ`. So at the end of a word, KeySwap asks the spelling dictionary built into macOS which version is a real word. `k.,k.` becomes `люблю`, and `ltkf.` becomes `дела.` with the period.

## Make it yours

### Any shortcut.

Keep ⌃⌥, pick another pair of modifiers like ⇧⌘, or record a key combination like ⌥Space.

### Any two layouts.

KeySwap automatically pairs your first Latin layout with your first non-Latin one, like English and Russian. Prefer Ukrainian, Belarusian or German? Choose any pair from the layouts enabled in System Settings.

### Quiet when you want it.

Pause KeySwap for 15 minutes, an hour or until you relaunch it. Exclude apps where it should never listen. Password managers are excluded from the start.

### In the menu bar. Or not.

Hide the icon right from Settings, or in System Settings › Menu Bar. To get back to Settings, open KeySwap again.

## Privacy

### Your keystrokes stay yours.

KeySwap has to see what you type to fix it. Here is what happens with every keystroke.

- **It only listens.** The keyboard tap is listen-only. KeySwap can’t block or change what you type.
- **It forgets quickly.** Typed text lives only in memory, up to 300 characters. It’s cleared on a click, a cursor move, an app switch or after 10 seconds of quiet. It’s never written to disk or to a log.
- **It stays offline.** There is no network code at all. No analytics, no update checks, no feedback forms.
- **It leaves your clipboard alone.** Text is retyped with key events, and selected text is read through Accessibility.
- **It can’t see passwords.** macOS hides secure text fields from keyboard taps.
- **It’s all Apple frameworks.** No third-party code.

### Two permissions.

| Permission | What it’s for |
| --- | --- |
| Input Monitoring | Seeing what you type, so there’s something to fix. |
| Accessibility | Retyping the text and reading the selection. |

After you allow Input Monitoring, click Relaunch in KeySwap. macOS turns the permission on only after the app restarts.

## Install

1. Download the latest KeySwap DMG from [Releases](https://github.com/IlyaPavl/KeySwap/releases/latest) and drag KeySwap to Applications.
2. Open it and allow the two permissions from the menu bar.
3. Type something in the wrong layout and press ⌃⌥.

KeySwap requires macOS 26 or later.

KeySwap isn’t notarized yet. If macOS won’t open it the first time, go to System Settings › Privacy & Security and click Open Anyway.

## Build from source

Open `KeySwap.xcodeproj` in Xcode 26 or later and run the KeySwap scheme. Swift 6, SwiftUI, no dependencies.

## License

MIT. See [LICENSE](LICENSE).
