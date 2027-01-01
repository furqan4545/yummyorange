# YummyOrange: the code

A Mac menu-bar app (macOS 13+, Swift, AppKit with some SwiftUI, no packages). Drag files, press a key, drop them on a
petal of a wheel: ⇧ converts, ⌘ opens tools, ⌥ acts. The SwiftPM target keeps the old name, `DropWheel`; the app is
`YummyOrange`.

## Commands

| | |
|---|---|
| Build the app | `./build.sh` → `build/YummyOrange.app` |
| Debug build | `swift build` → `.build/debug/DropWheel` |
| One suite | `.build/debug/DropWheel --selftest <name>` |
| All suites (15 min) | `Tests/test.sh` |
| Run without the app | `--list`, `--convert docx f.pdf`, `--tool editpdf --opt find=a --opt replace=b f.pdf` |
| Draw a window offscreen | `--snapshot <id> out.png [--opt k=v] [file]` |
| Release | `Tools/updates/release.sh` (signs, notarizes, writes the feed into `Website/public`) |

## How a drop works

`DragMonitor` (drag pasteboard + keys) → `WheelOverlay` → `Registry` (`Extensions.swift`) lists the petals →
`JobRunner` (`Jobs.swift`) runs one off the main thread → `ResultsPresenter` (`ResultsShelf.swift`) shows the new files.

A feature is one `FeatureModule` in its own file, listed in `Registry.modules`. It gives `WheelCommand`s (petals), and
optionally a launch hook, menu items, a `snapshot` and a `selfTest`. `run` works from options alone, so the command line
does what the window does.

## Files in `Sources/DropWheel`

| Files | What |
|---|---|
| `AppDelegate`, `AppShell*`, `Settings*`, `MenuBarIcon`, `Updater` | app, menu, settings, updates (Ed25519-signed feed) |
| `DragMonitor`, `HoldKeyTap`, `Wheel*`, `Theme*` | the gesture, the wheel, its looks and sounds |
| `Converter`, `FFmpeg*`, `Formats`, `MoreFormats`, `TargetSize` | images (ImageIO), audio and video (ffmpeg) |
| `PDFEdit*`, `PDFContentRuns`, `PDFObject*` | Edit PDF: parser, runs and lines, fonts, moving, the check before saving |
| `PDFTools`, `PDFExtras*`, `PDFOrganizer`, `PDFSVG*` | other PDF tools |
| `TextDocuments*`, `Markdown*`, `EPUB*`, `EbooksAndPages*`, `Pages*`, `PPT*`, `XLS*`, `ODS*`, `Spreadsheets*`, `CSVCodec` | documents, read and written by our own code |
| `Zip`, `Archives` | archives |
| `Image*` | Adjust, Annotate, Crop, Redact, Add Background |
| `Media*` | audio and video editors: Trim, Split, Merge, Bleep, Speed, Crop, Redact, Snapshot |
| `LinkDownload` | videos from links (yt-dlp, fetched on first use) |
| `Clothesline*` | the string of files under the notch: `Engine` (physics and timing, no windows), `View`, `Clothesline` (panel, pointer), `Shots` and `Screenshots` (screenshots), `Hanging` (always or on hover) |
| `Shelf*`, `ResultsShelf` | the shelf, and where new files show |
| `Welcome*` | the tour |
| `*Tests`, `*SelfTest` | self-tests, debug builds only |

`Website/public` is yummyorange.com (Vercel, on push to `main`). `Website/tools/make-guides.py` writes its guides. The posts from 2026 keep their root addresses (`/<slug>`, Google knows them): never move them. New posts go to `/blog/<slug>`: set that as the article's canonical.

## Rules

- The input file is never changed: results are new files next to it.
- Edit PDF saves only what its check accepts (`PDFEditVerify`): nothing else on the page may move.
- Nothing blocks the main thread, and nothing polls that an event can tell.
- A self-test never touches real settings, the clipboard, the Desktop or the screen.
- Test what you changed; a fix comes with a check that fails without it.
- Few words, in the app and here: no new documents, no tooltips, no blurbs.
