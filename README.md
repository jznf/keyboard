# US Czech keyboard layout for macOS

Apple's U.S. keyboard layout with Czech letters on the Option key, so you can
type English, code and Czech without switching layouts.

Without Option, every key behaves exactly as on the U.S. layout. With Option
held, a key types what the same key types on a Czech keyboard.

It is a single `.keylayout` file: plain data that macOS reads itself. Nothing
runs in the background and no permissions are needed.

## Keys

| Press | Get |
| --- | --- |
| Option + `1 2 3 4 5 6 7 8 9 0 -` | `+ ě š č ř ž ý á í é =` |
| Option + `[` | `ú` |
| Option + `;` | `ů` |
| Option + `=`, then a letter | čárka: `á é í ó ú ý` (also `ĺ ŕ ń ś ź ć`) |
| Option + Shift + `=`, then a letter | háček: `č ď ě ň ř š ť ž` (also `ľ`; `u` gives `ů`, `o` gives `ô`) |
| Option + Shift + any key above | the capital: `Ě Š Č Ř Ž Ý Á Í É Ú Ů` |
| Caps Lock on, Option + any key above | the capital as well |
| Option + Shift + `E` | `€` |

For a capital with a dead key, type the dead key and then the capital letter:
Option + Shift + `=`, then Shift + `D` gives `Ď`. A dead key followed by Space
types the bare accent (`´` or `ˇ`).

## Install

```sh
./install.sh
```

Then add the layout once: System Settings > Keyboard > Text Input > Edit… > `+`,
pick **US Czech** (listed under "Others", or use the search field), and select
it from the input menu in the menu bar. If it is not listed, log out and back
in. Once it works you can remove the other layouts from the list so there is
nothing left to switch between.

To use it on the login screen too, copy it system-wide:

```sh
sudo cp US-Czech.keylayout "/Library/Keyboard Layouts/"
```

To uninstall, remove **US Czech** from the input sources and delete
`~/Library/Keyboard Layouts/US-Czech.keylayout`.

## What it replaces

These U.S. Option symbols give up their keys. Everything else on the Option
layer is unchanged.

| Keys | U.S. symbols replaced |
| --- | --- |
| Option + `1 2 3 4 5 6 7 8 9 0 - =` | `¡ ™ £ ¢ ∞ § ¶ • ª º – ≠` |
| Option + `[`, Option + `;` | `“` and `…` |
| Option + Shift + `2 3 4 5 6 7 8 9 0 =` | `€ ‹ › ﬁ ﬂ ‡ ° · ‚ ±` |
| Option + Shift + `[`, Option + Shift + `;` | `”` and `Ú` |
| Option + Shift + `E` | `´` |

Of these, `€` moved to Option + Shift + `E`, `Ú` is now Option + Shift + `[`,
and `´` is Option + `=` then Space. The rest are available from the Character
Viewer (Control + Command + Space), or you can give them a key by editing the
layout.

The U.S. dead key Option + `E` still works and now also makes `ý ĺ ŕ ń ś ź ć`.

## Things to know

- **Terminals that use Option as Meta** (iTerm2, Terminal, the VS Code
  terminal) take the Option key for themselves. In iTerm2, set the left Option
  key to "Esc+" and leave the right one on "Normal" to keep both.
- **Apps with their own Option shortcuts** win over the layout for those keys.
- **Remote desktops and virtual machines** receive key codes, so the layout of
  the remote system applies there.

## Changing the layout

Edit `US-Czech.keylayout` directly; the comments in the file explain its
structure. Then run:

```sh
./tools/check.sh
```

It installs the file and lists every key and dead-key sequence that differs
from Apple's U.S. layout, as macOS actually interprets it. If macOS cannot
load the file, it prints the error instead. Log out and back in afterwards so
running apps pick up the change.

Two rules the file format enforces: write `& " < >` as `&#x0026;` `&#x0022;`
`&#x003C;` `&#x003E;` (named entities such as `&amp;` are silently dropped),
and never put `--` inside a comment.
