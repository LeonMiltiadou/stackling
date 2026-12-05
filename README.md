<p align="center">
  <img src="Resources/AppIcon.png" width="128" alt="Stackling icon: a little stack of cards with a smiling face">
</p>

<h1 align="center">Stackling</h1>

<p align="center"><strong>A little stack that keeps your screenshots.</strong></p>

<p align="center">A free, open-source app for Mac. Every screenshot you take waits in a neat
stack in the corner of your screen until you're ready to use it.</p>

<p align="center"><a href="https://stackling.leonm.co.uk"><strong>stackling.leonm.co.uk</strong></a> ·
<a href="../../releases/latest/download/Stackling.zip"><strong>Download for Mac</strong></a></p>

<p align="center">
  <img src="site/images/demo.gif" width="720" alt="Demo: three screenshots land in the stack, it shrinks into a small box, a click opens it, a card is copied and leaves">
</p>

---

## Why you might like it

When you take a screenshot on a Mac, a thumbnail pops up for a few seconds and slides away, and the
file lands on your Desktop with everything else. Stackling keeps it within reach instead:

- **Screenshots wait for you.** They stack up in the bottom-left corner. Copy one, drag it into Slack or
  an email, or mark it up, whenever you're ready.
- **Better captures.** The screen freezes while you pick an area, so menus and hover effects stay put.
- **Mark up in seconds.** Arrows, boxes, text, highlights, and redaction.
- **No more messy Desktop.** Shots go into a tidy folder and clean themselves up 3 days after use, or 14 days if untouched.

It's small, it runs quietly in your menu bar, and nothing leaves your Mac unless you ask it to.

## Get it

1. Download **Stackling.zip** from the [latest release](../../releases/latest)
2. Unzip it and drag **Stackling** into your **Applications** folder
3. Open it

**"Stackling can't be opened because Apple cannot check it"?** That's macOS being careful with apps
that don't come from the App Store yet. To open it anyway:

1. Click **Done** on that message
2. Open **System Settings → Privacy & Security**
3. Scroll down and click **Open Anyway** next to Stackling, then confirm

You only have to do this once. The first time you take a screenshot, macOS also asks for
**Screen Recording** permission. Stackling needs that to freeze your screen. Turn it on, then reopen Stackling.

Requires macOS 14 (Sonoma) or newer. Works on Apple Silicon and Intel Macs.

## The basics

| Press | To |
| --- | --- |
| `⇧⌘4` | Capture an area. The screen freezes and a magnifier shows exact pixels |
| `⇧⌘8` | Capture a window: hover it and click |
| `⇧⌘9` | Capture the whole screen |
| `⇧⌘3` / `⇧⌘5` | The Mac's own tools still work, and their shots land in the stack too |
| Dock icon (or `⌘L` in Stackling) | Open the recent tray of every shot |

A finished recording from the Mac's own tools joins the stack when the file appears, even if the recording ran longer than 30 seconds. A still still has to be under 30 seconds old. Files already in the save folder when Stackling starts watching are left alone.

Each new shot slides into the stack. **Hover a card** to see what you can do with it:

| Do this | What happens |
| --- | --- |
| **Copy** | Copies it, ready to paste anywhere |
| **Drag** it | Drops it into any app: Slack, Mail, Figma, Finder… |
| **Edit** (or double-click the picture) | Opens the editor to mark it up |
| **✕** | Takes it off the stack. The file stays safe |

After 10 quiet seconds the stack shrinks into a small box in its corner, though not while your
pointer is on it or heading for it. Click it to open the stack again. If it's ever in your way, drag it anywhere by the **✥** handle on a card.

Closed a card by accident? The menu bar icon has **Bring Back Last Shot** and **Recently Dismissed**.

Took a burst of shots? Expand the stack and click its title ("6 screenshots") for **Copy All** (oldest
first, so steps paste in order) and **Clear All**.

Drag the stack by its **✥** handle and it stays wherever you leave it. Drop it near the corner and it
snaps back, or click **↙**.

## The recent tray

Click Stackling's **Dock icon** (or press `⌘L` while Stackling is in front) for every shot under Pictures › Stackling, newest first, including shots already in folders.

- Click to select, `⌘`-click or `⇧`-click for more, or drag a box around several. `⌘A` selects everything shown.
- `Return` or a double-click opens the shot. `⌘C` copies it.
- **Drag** shots into any app. **Put Back** puts them on the stack again.

<p align="center"><img src="site/images/library.jpg" width="720" alt="The recent tray: shots newest first, with Copy, Put Back, and Open"></p>

## Marking up

Double-click a screenshot, or press Edit, to open the editor. The tools each have a one-letter shortcut: **A**rrow,
**R**ectangle, **T**ext, **H**ighlighter and redact (**X**), which covers part of the picture.

Your edits stay editable. Reopen a screenshot any time. Hold Command and drag a mark to move it, then press Delete to remove it. Copy and drag always include your edits.

## Keeping things tidy

Screenshots save to **Pictures › Stackling** instead of your Desktop. New shots stay loose at the top of that folder.

- **Loose shots you're done with clear themselves out**:

  | What you did with a loose shot | What happens |
  | --- | --- |
  | Copied or dragged it somewhere, then nothing else | Goes to the Trash 3 days after you last used it |
  | Never touched it | Goes to the Trash after 14 days |
  | Already in a folder, edited, or still on the stack | Stays |

  The Trash keeps things for 30 days. Change the timings in **Settings → Library**.
  On launch, Stackling shows any file over 1 GB anywhere in the library, folders included, so a huge recording that was filed away isn't hidden.
- Shots already in folders stay where they are. Cleanup does not enter folders.
- Got a Desktop full of old screenshots? **Settings → Library → Move Desktop Screenshots Into the Library…**
  moves them in one go (it asks first, and only moves screenshots).

## Settings

Open **Settings** from the menu bar icon (or press `⌘,`). You can change how quickly the stack
shrinks, where screenshots are saved, how soon loose shots are cleared, whether new shots are copied automatically,
and whether Stackling handles `⇧⌘4` or leaves it to macOS.

## Your privacy

Stackling works entirely on your Mac. It doesn't have an account and doesn't send anything anywhere.

It asks for **Screen Recording**, to freeze the screen while you pick an area.

## Helping shape Stackling

**Settings → General → Keep an activity log on this Mac** notes which features you use and how you
start them (a key, a button, a menu, a drag), and which app each shot was taken in. It never records
file names, window titles or anything in your shots, and it never leaves your Mac. It's off unless you
turn it on. If you build from source, `scripts/activity.sh [days]` summarises it: what you do first with
a new shot, what you use most, and what you've never touched.

## What it changes on your Mac, and uninstalling

To avoid two previews, Stackling turns off the Mac's own floating screenshot thumbnail. It also takes over
`⇧⌘4` for its frozen-screen capture, and moves your screenshot folder from the Desktop to
Pictures › Stackling. It remembers how everything was before.

To remove it, choose **Stackling › Uninstall Stackling…** from the menu bar while Stackling is open.
That puts every one of those settings back, deletes the app and its settings, and leaves your
screenshots exactly where they are.

## Questions and ideas

Found a bug or have an idea? [Open an issue](../../issues). Stackling is a personal project, so there's
no promise of a quick reply, but everything gets read. Pull requests are welcome as suggestions. Changes
are reviewed and merged by the maintainer.

## For developers

Stackling is written in Swift (AppKit and SwiftUI) and builds with the Swift toolchain that comes
with Xcode.

```sh
git clone https://github.com/LeonMiltiadou/stackling.git
cd stackling
scripts/build.sh install   # build, copy to /Applications and open
swift test                 # run the tests
scripts/dev.sh check       # a hidden Stackling Dev uses the stack while you keep working
scripts/logs.sh 10m        # see what the app did in the last 10 minutes
```

[`AGENTS.md`](AGENTS.md) explains how the app is put together, its conventions and how to debug it.
It's written for AI coding assistants, and it's a good read for people too.

Stackling used to be called Stackshot. Updating from it carries your settings, library and edits across.

## Licence

[MIT](LICENSE). Use it, change it and share it, with credit.
