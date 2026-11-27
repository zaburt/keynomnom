# keynomnom

Randomly eats keystrokes on Linux, with a safe mode that never drops any.

    sudo ruby bin/keynomnom -p 0.3 -t 60 /dev/input/by-id/<your>-kbd

- Ctrl+Alt+S toggles safe mode (`--toggle-combo`); typing the safe word (default `unlock`) does too.
- Ctrl+Alt+Q quits (`--quit-combo`). Combos are written like `ctrl+shift+f1`. Modifiers are never dropped.
- Run `ruby bin/keynomnom --list` to find your keyboard; entries marked `[keyboard]` are real keyboards. Pick the right `eventN`: a wrong one starts fine but never sees your keys (a warning is printed after 5 seconds).
- Needs access to `/dev/input/*` and `/dev/uinput` (root or `input` group).
- Use `-t SECS` while testing so a bug can't lock you out.
- `-d` / `--debug` logs every key event and decision (and safe-mode changes) to stderr.
- `-n` / `--dry-run` reads the keyboard without grabbing it or creating the virtual keyboard, and prints what would be dropped. Nothing is actually eaten, so it is safe to try first.

## How it works

1. **Grab:** keynomnom opens the keyboard's evdev device (`/dev/input/eventN`) and takes an exclusive grab (`EVIOCGRAB`), so the desktop no longer receives the real keystrokes.
2. **Re-emit:** it creates a virtual keyboard through `/dev/uinput` and writes every event it lets through to it. The desktop sees only that virtual keyboard.
3. **Decide per keystroke:** on each key press, `Keynomnom::Filter` draws a random number against the drop probability (`-p`). The decision is remembered, so the autorepeat and release of that key get the same fate. Dropping only a press or only a release would leave keys stuck or send a release with no press.
4. **Never dropped:** modifiers (Ctrl, Shift, Alt, Meta), so shortcuts and the safe combos keep working. Non-key events, such as sync markers, are always forwarded.
5. **Safe mode:** while on, nothing is dropped. Toggle it with the toggle combo or by typing the safe word. The filter keeps a rolling buffer of the last few non-modifier keys and compares it with the safe word.
6. **Exit:** the quit combo, `-t` timeout, or an error releases the grab and removes the virtual keyboard, so the physical keyboard works normally again.

Combo keys are checked before the drop decision, so they always get through. They are also forwarded to applications, so pick combos that don't clash with your desktop shortcuts.

### Layout

- `bin/keynomnom`: command-line entry point
- `lib/keynomnom/filter.rb`: drop logic and combo/safe-word tracking; pure Ruby with no device access, so it is unit-tested
- `lib/keynomnom/evdev.rb`: ioctl constants, event parsing, uinput virtual keyboard
- `lib/keynomnom/eater.rb`: read loop tying the device, filter and virtual keyboard together
- `lib/keynomnom/keys.rb`: key codes and combo parsing

Tests: `rake test`

## License

Licensed under [GNU GPLv2](LICENSE).

Copyright (c) 2026 Onur Küçük (onur [at] delipenguen.net)
