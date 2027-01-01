---
title: "How to Speed Up a Video on a Mac: 3 Free Ways to Save It"
description: "Speed up a video on a Mac for free with iMovie, a drag-and-drop app or FFmpeg, keep voices at normal pitch, and see why QuickTime can't save the speed."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/speed-up-video-on-mac"
slug: "speed-up-video-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A macro close-up of the fast-forward button on a remote control."
tags: ["speed up video", "Mac", "iMovie", "QuickTime Player", "video editing"]
lastUpdated: "2026-12-05"
---

To speed up a video on a Mac and save it, use iMovie, Apple's free editor. Select the clip, click **Speed** and choose **Fast**, which starts at 2x ([Apple](https://support.apple.com/guide/imovie/mov6c442b2eb/mac)). Then save the faster copy with **File > Share > File** ([Apple](https://support.apple.com/guide/imovie/move6e0cb2ad/mac)).

No iMovie? A free drag-and-drop app or FFmpeg in Terminal saves a faster copy too. Want the video shorter rather than faster? [Trim it instead](https://yummyorange.com/blog/trim-video-on-mac).

> **Key Takeaways**
>
> - **Free, and it saves the file:** iMovie's Speed button, then Fast, with presets from 2x to 20x.
> - **Keep voices normal:** tick Preserve Pitch, or sped-up speech comes out high, like a chipmunk.
> - **QuickTime only plays faster.** Its Export As menu has no speed option.
> - **Photos can't speed anything up.** Its speed menu only goes slower.
> - **Skip upload sites:** the FBI warned in March 2025 that some free online converter sites spread malware.

## Which method should you use?

Two built-in apps won't do it: QuickTime only plays faster, and Photos only slows down. Pick from the first four rows.

<!-- UNIQUE INSIGHT: A pick-by-need table built from Apple's separate guides for iMovie, QuickTime Player, Photos and Final Cut Pro, the App Store listings, the FFmpeg docs and the product facts. The research found no neutral comparison among the ranking pages, which are all vendor pages. -->

| Tool | Saves a faster file? | Speeds | Catch |
|---|---|---|---|
| iMovie (free) | Yes | 2x, 4x, 8x, 20x or Custom | Current version needs macOS 26.6+, 3.6 GB |
| Drag-and-drop app (free) | Yes | 1.25×, 1.5×, 2×, 4× | macOS 13+, Apple silicon |
| FFmpeg in Terminal (free) | Yes | Any | Install it, then type commands |
| Final Cut Pro | Yes | Presets or an exact rate | $299.99 |
| QuickTime Player (built in) | No, playback only | 1.1x up to 60x | No speed option on export |
| Photos (built in) | No | Slower only | No faster option |

## Method 1: iMovie (free from Apple)

iMovie exports the faster clip as a new video file. It's free, but the current version (10.4.6) needs macOS 26.6 or later and is a 3.6 GB download ([US App Store listing](https://apps.apple.com/us/app/imovie/id408981434), checked December 2026).

1. Open iMovie, start a new movie and add your video to the timeline.
2. Select the clip, click **Speed** and choose **Fast** from the pop-up menu.
3. Click a speed: **2x** (the default), **4x**, **8x** or **20x** ([iDownloadBlog](https://www.idownloadblog.com/2019/10/04/change-speed-imovie-mac-ios/)).
4. Tick **Preserve Pitch** above the viewer, so voices keep their normal pitch.
5. Choose **File > Share > File**, pick a quality and save.

These steps follow Apple's guides to [changing clip speed](https://support.apple.com/guide/imovie/mov6c442b2eb/mac) and [exporting a file](https://support.apple.com/guide/imovie/move6e0cb2ad/mac).

**Check:** play the clip before you export. Voices should sound normal, only faster.

- **Fine-tune:** drag the speed slider at the top of the clip.
- **Exact speed:** choose **Custom** from the same pop-up menu.
- **Cinematic-mode clips:** Apple says their effects don't work with speed changes.

### Speed up just one part

1. Hold **R** and drag across the part of the clip you want faster.
2. Choose **Fast** or **Custom** from the Speed menu.
3. Tick **Smooth** so the speed changes gradually.

## Method 2: Drag-and-drop app

YummyOrange, a free and open-source (MIT) Mac app, saves a faster copy straight from a drag, with no project or timeline. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. With the app running, start dragging the video and press **⌘ Command**. A wheel of actions opens under the pointer.
2. Let go on **Speed…**.
3. Choose **1.25×**, **1.5×**, **2×** or **4×**.
4. Leave **Keep pitch** ticked and click **Change Speed**.

![A video is dragged on a Mac and a wheel of video tools opens under the pointer, which rests on Speed.](app-demo.gif)

**Check:** at 2×, "trip.mp4" gets a new copy called "trip 2x.mp4" beside it.

- An MP4 stays an MP4 and a MOV stays a MOV, at the video's own frame rate. The picture is re-encoded.
- Drop several videos at once for a faster copy of each. It remembers your last speed.
- Podcasts, voice memos and lectures work too.
- Only one part? [Split the video](https://yummyorange.com/blog/split-video-into-parts-on-mac), speed up that part, then Merge the parts back.
- Everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 3: FFmpeg in Terminal

FFmpeg is a free command-line tool. It speeds up the picture with `setpts` and the sound with `atempo` ([FFmpeg filters documentation](https://ffmpeg.org/ffmpeg-filters.html)). It isn't built into macOS. With Homebrew, install it with `brew install ffmpeg`.

Twice as fast:

```bash
ffmpeg -i input.mp4 -vf "setpts=0.5*PTS" -af "atempo=2.0" output-2x.mp4
```

Four times as fast:

```bash
ffmpeg -i input.mp4 -vf "setpts=0.25*PTS" -af "atempo=2.0,atempo=2.0" output-4x.mp4
```

A whole folder at 2x (type `cd ` with a space, drag the folder into Terminal, press Return, then run):

```bash
for f in *.mp4; do ffmpeg -i "$f" -vf "setpts=0.5*PTS" -af "atempo=2.0" "${f%.*} 2x.mp4"; done
```

**Check:** the new file runs half as long as the original (a quarter at 4x).

- `setpts` takes 1 ÷ your speed: 0.5 for 2x, 0.25 for 4x.
- `atempo` accepts 0.5 to 100, but above 2 it skips audio samples. Chain `atempo=2.0` filters, as in the 4x line, for cleaner sound.
- Files end in `.MP4` or `.mov`? Change `*.mp4` to match.

## Already own Final Cut Pro?

Final Cut Pro speeds up clips too, but it costs $299.99 and needs macOS 26.6 or later ([US App Store listing](https://apps.apple.com/us/app/final-cut-pro/id424389933), checked December 2026). If you have it ([Apple](https://support.apple.com/guide/final-cut-pro/ver40b00150/mac)):

- Select the clip, open the **Retime** pop-up menu, choose **Fast** and pick a preset.
- Choose **Custom** to set an exact Rate or Duration.
- Press **Command-R** to open the Retime Editor.
- Preserve Pitch is on by default.

## Which speed should you pick?

Divide the running time by the speed. At 2x, a 10-minute video lasts 5 minutes. At 20x, it lasts 30 seconds.

![Bar chart of a 10-minute video's running time: 10:00 at 1x, 8:00 at 1.25x, 6:40 at 1.5x, 5:00 at 2x, 2:30 at 4x, 1:15 at 8x and 0:30 at 20x.](running-time-by-speed.svg)

*Plain arithmetic: divide the running time by the speed.*

Our rule of thumb:

- **Speech** (lectures, tutorials, podcasts): 1.25x to 2x, with pitch kept. iMovie's presets start at 2x, so drag its speed slider or choose Custom for less.
- **Screen recordings and scenery:** 4x to 20x. A 40-minute screen recording plays in 10 minutes at 4x.

![A cheetah sprints across grass, captioned 'My 40-minute screen recording' and 'After one click on 4x'.](meme-cheetah-4x.jpg)

*Base photo: [“Cheetah Run”](https://commons.wikimedia.org/wiki/File:Cheetah_Run.jpg) by Mark Dumont, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

Still too big to share? See how to [make a screen recording smaller](https://yummyorange.com/blog/reduce-screen-recording-size-on-mac).

## Can QuickTime Player speed up a video?

Only while it plays. QuickTime's **File > Export As** offers 4K, 1080p, 720p, 480p or Audio Only, with no speed option ([Apple](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)). To watch faster ([Apple](https://support.apple.com/guide/quicktime-player/qtp6cee0761b/mac)):

- Click **Fast Forward** to step through 2x, 5x, 10x, 30x and 60x.
- **Option-click** it for finer steps, from 1.1x to 2x.
- Or set **More Controls > Playback Speed** before you press play.

## Can Photos speed up a video?

No. The speed menu in Photos (click **Edit**, then **Adjust**) lists Normal, Half, Quarter and One-fifth, with nothing faster than Normal ([Apple](https://support.apple.com/guide/photos/phte8a1fcd79/mac)).

- Half needs footage shot at 60 fps or more.
- Quarter and One-fifth need 120 fps or more.
- To speed up a clip from your library, export it first (**File > Export**), then use Method 1 or 2.

## Should you use an online speed-up site?

You don't need one: every method above runs on your Mac. An online tool usually means uploading your video, unless the site says it works in your browser.

- **Malware risk:** in March 2025, the FBI's Denver field office warned that some free online file converter and downloader sites deliver malware and can harvest personal data ([FBI](https://www.fbi.gov/contact-us/field-offices/denver/news/fbi-denver-warns-of-online-file-converter-scam)). [Malwarebytes](https://www.malwarebytes.com/blog/news/2025/03/warning-over-free-online-file-converters-that-actually-install-malware) reported the same warning.
- **Already caught out?** The FBI asks victims to report it at [ic3.gov](https://www.ic3.gov).

## FAQ

### Why does my sped-up video sound like a chipmunk?

Speeding sound up like a tape raises its pitch. Each tool has a fix:

- **iMovie:** tick Preserve Pitch above the viewer.
- **Final Cut Pro:** Preserve Pitch is on by default.
- **Drag-and-drop app:** leave Keep pitch ticked. Untick it if you want the tape effect.
- **FFmpeg:** `atempo` changes the speed, not the pitch.

### Does speeding up a video lower its quality?

It can. Every method that saves a faster copy re-encodes the picture, so the export settings decide how much detail survives.

- **iMovie:** pick a higher Quality preset, or Custom, whose slider shows the estimated file size before you save ([Apple](https://support.apple.com/guide/imovie/move6e0cb2ad/mac)).
- **Too big to send afterwards?** See how to [email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac).

### How do I slow a video down instead?

- **iMovie:** choose Slow instead of Fast in the Speed menu.
- **Drag-and-drop app:** pick 0.25×, 0.5× or 0.75× in the same window.
- **Photos:** Half, Quarter or One-fifth, for high-frame-rate footage.
- **FFmpeg:** `setpts=2.0*PTS` with `atempo=0.5` plays at half speed.

## The bottom line

Save the speed with iMovie, the drag-and-drop app or FFmpeg, and keep pitch on whenever someone is talking. QuickTime is for watching faster, not saving.

More video guides:

- [Turn a video into a GIF](https://yummyorange.com/blog/video-to-gif-on-mac)
- [Crop a video](https://yummyorange.com/blog/crop-video-on-mac)
- [Remove the sound from a video](https://yummyorange.com/blog/remove-audio-from-video-on-mac)

*Cover photo: [“Fast Forward Icon - Macro photography of a remote control”](https://commons.wikimedia.org/wiki/File:Fast_Forward_Icon_-_Macro_photography_of_a_remote_control.jpg) by Maximilian Schönherr, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
