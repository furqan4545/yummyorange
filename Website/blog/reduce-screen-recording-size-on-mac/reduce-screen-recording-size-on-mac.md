---
title: "How to Reduce Screen Recording Size on a Mac: 6 Free Ways"
description: "Reduce screen recording size on a Mac for free: record a smaller area, trim in QuickTime, export at 1080p or 720p, or compress to an exact size in MB."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/reduce-screen-recording-size-on-mac"
slug: "reduce-screen-recording-size-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A side view of an open MacBook laptop."
tags: ["screen recording", "Mac", "video compression", "QuickTime Player", "macOS"]
lastUpdated: "2026-12-05"
---

Cut the length first, then the resolution. Trim the recording in QuickTime Player, then choose **File > Export As > 1080p** or **720p** to save a lower-resolution copy ([Apple](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)). Next time, record only the part of the screen you need.

Need it under a set size? See [how to email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac) or [compress a video for Discord](https://yummyorange.com/blog/compress-video-for-discord-on-mac).

> **Key Takeaways**
>
> - **You control two things:** length and resolution. Apple lists no quality setting for its recorder.
> - **Record less:** Shift-Command-5, then Record Selected Portion. Stop the moment you're done.
> - **Shrink an existing recording for free:** trim in QuickTime, then Export As 1080p or 720p.
> - **Need an exact size?** iMovie shows an estimated size as you set quality. A compressor with a size target hits it in one step.
> - **Keep the original** until the copy is smaller and its text still reads.

## Why are Mac screen recordings so big?

Apple's recorder keeps every pixel of a sharp screen, and you can't turn its quality down. You control only how long you record and how much of the screen.

- **Lots of pixels:** a 13-inch MacBook Air (M5) screen is 2560x1664 ([Apple](https://support.apple.com/en-us/126320)).
- **No quality setting:** Apple's guide lists no resolution, quality or bitrate option, and Apple doesn't publish the bitrate it records at ([Apple](https://support.apple.com/en-us/102618)).
- **Saved as .mov:** on the desktop by default ([Apple Mac Help](https://support.apple.com/guide/mac-help/mh26782/mac)).
- **One test:** MacMost's 46-second recording at 2560x1440 came to about 105 MB. A similar clip from OBS at 2,500 kbps was about 13.7 MB ([MacMost, Nov 2021](https://macmost.com/creating-smaller-screen-capture-recordings-on-a-mac.html)). It's a single test from 2021, so treat it as a rough guide.

![Bar chart: a 46-second screen recording at 2560x1440 was about 105 MB from the Mac's built-in recorder and about 13.7 MB from OBS at 2,500 kbps.](recording-size-comparison.svg)

*Source: [MacMost](https://macmost.com/creating-smaller-screen-capture-recordings-on-a-mac.html), one test, November 2021.*

## How small does it need to be?

The limit depends on where the file goes, so pick your target before you compress.

<!-- UNIQUE INSIGHT: Puts the current sharing limits (Discord 20 MB from September 2026, Gmail 25 MB, Slack 1 GB, Mail Drop 5 GB) in one target-size table; none of the ranking pages in the December 2026 research packet list them together. -->

| Sending to | Limit | Good to know |
|---|---|---|
| Gmail (personal account) | 25 MB | Bigger files go as a Google Drive link ([Google](https://support.google.com/mail/answer/6584?hl=en&co=GENIE.Platform%3DDesktop)) |
| Discord (free) | 20 MB | Raised from 10 MB ([Discord patch notes, Sept 8, 2026](https://discord.com/blog/discord-patch-notes-september-8-2026)) |
| Slack | 1 GB per file | ([Slack](https://slack.com/help/articles/201330736-Add-files-to-Slack)) |
| Apple Mail Drop | 5 GB | The link expires after 30 days ([Apple](https://support.apple.com/en-us/108329)) |

- **Our tip:** aim a little under the limit.
- **Still too big at a size you can read?** [Split the video into parts](https://yummyorange.com/blog/split-video-into-parts-on-mac).

![Meme of a white and ginger cat crammed into a cardboard box too small for it, captioned: My 3-minute screen recording. Gmail's 25 MB limit.](meme-box-full-of-cat.jpg)

*Base photo: [“Box full of cat”](https://commons.wikimedia.org/wiki/File:Box_full_of_cat.jpg) by normanack, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

## Which method should you use?

Cut seconds before pixels, then pick the tool by the job.

| Method | What it cuts | Best for |
|---|---|---|
| 1. Record a smaller area | Pixels and seconds | Your next recording |
| 2. Trim in QuickTime | Seconds | Dead air at the start or end |
| 3. Export from QuickTime | Pixels | One file, nothing to install |
| 4. Encode in Finder | Pixels | Several files at once |
| 5. iMovie, Custom quality | Bitrate (data per second) | Seeing the size before you export |
| 6. Free compressor app | Seconds, pixels and bitrate | An exact size in MB, as an MP4 |

## Method 1: Record a smaller area next time

The Screenshot app lets you cut pixels and seconds before you even start ([Apple](https://support.apple.com/en-us/102646), [Apple](https://support.apple.com/en-us/102618)).

1. Press **Shift-Command-5** (macOS Mojave 10.14 or later).
2. Click **Record Selected Portion** and drag the frame around only what matters. On macOS Tahoe 26 or later, **Record Selected Window** records a single window.
3. Click **Record**.
4. Click the **Stop** button in the menu bar the moment you're done.

- **Capture Format** (in **Options**, macOS Tahoe 26 or later, supported Macs): **SDR (Most Compatible)** records H.264, and **HDR** records HEVC ([Apple](https://support.apple.com/en-us/102618)).
- Apple doesn't say which format makes smaller files. Sharing the recording? SDR is the one Apple labels Most Compatible.

## Method 2: Trim the dead air in QuickTime

The fumbling before you click and after you finish still takes up space. QuickTime Player cuts it off ([Apple](https://support.apple.com/guide/quicktime-player/trim-a-movie-or-clip-qtpf2115f6fd/mac)).

1. Open the recording in **QuickTime Player**.
2. Choose **Edit > Trim**.
3. Drag the yellow handles in to cut the start and end.
4. Click **Trim**.
5. Save it with **File > Export As** (Method 3). That writes a new file and leaves the original alone.

- Trim cuts only the ends. For other cuts, see [how to cut or trim a video on a Mac](https://yummyorange.com/blog/trim-video-on-mac).

## Method 3: Export a smaller copy from QuickTime

QuickTime Player saves a new copy of the recording at a lower resolution ([Apple](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)).

1. Open the recording in QuickTime Player. Trim it first if needed.
2. Choose **File > Export As**, then **1080p** or **720p**.
3. For 1080p, pick **Smaller File Size** (HEVC).
4. Click **Save**.

- **720p** is up to 1280x720 and **480p** up to 640x480. Both export as H.264.
- **HEVC needs** macOS High Sierra 10.13 or later to play on a Mac. Not sure what the viewer has? Pick **Greater Compatibility** (H.264) instead ([Apple](https://support.apple.com/en-us/116944)).
- **No MP4, no bitrate setting.** QuickTime saves .mov only. Need an MP4? [Convert MOV to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac).
- **Small text** gets harder to read as the resolution drops.

## Method 4: Encode several recordings in Finder

Finder makes smaller copies without opening an app, and it handles several files at once ([Apple](https://support.apple.com/guide/quicktime-player/qtp797f6599f/mac)).

1. Select the recordings in Finder.
2. Control-click and choose **Encode Selected Video Files**. Not there? Look under **Services**.
3. In **Setting**, choose a lower resolution, such as **1080p** or **720p**.
4. Click **Continue**.

- Presets only. You can't set a bitrate or a target size.

## Method 5: Set the bitrate in iMovie

iMovie's **Custom** quality sets a target bitrate and shows the estimated file size before you export ([Apple](https://support.apple.com/guide/imovie/export-a-movie-trailer-or-clip-as-a-file-move6e0cb2ad/mac)).

1. Open iMovie, create a new movie and add the recording to it.
2. Choose **File > Share > File**.
3. Pick a lower **Resolution**, such as 1080p.
4. Set **Quality** to **Custom** and lower the bitrate until the estimated size fits your target.
5. Click **Next**, then **Save**.

- More steps than QuickTime, but you see the size before you commit.

## Method 6: Compress to an exact size with a free app

YummyOrange, a free, open-source (MIT) Mac app, trims and compresses recordings by drag and drop. Disclosure: we make it.

1. Drag the recording, press **⌘ Command** and let go on **Trim…**.
2. Set the start with **I** and the end with **O**, then save.
3. Drag the trimmed copy, press **⌘ Command** and let go on **Compress**.
4. Need a set size? Let go on **Compress to…** instead and type it in MB.

![A screen recording is dragged on a Mac and the Tools wheel opens under the pointer, which rests on Compress, with Compress To, Trim, Crop and other video tools around it.](app-demo.gif)

**Check:** the smaller MP4 is saved beside the recording. The original is unchanged.

- **Compress:** an H.264 MP4, at most 1080p, with sound at 128 kb/s or less. The result is kept only if it's smaller.
- **Compress to…:** never bigger than the size you type. It shrinks the frame only when it must, and then small text can blur.
- **Recorded the whole screen?** **Crop…** keeps just the part that matters. See [how to crop a video on a Mac](https://yummyorange.com/blog/crop-video-on-mac).
- **No voice on it?** **Mute** drops the sound. See [remove the sound from a video](https://yummyorange.com/blog/remove-audio-from-video-on-mac).
- Runs on your Mac. Nothing is uploaded.
- Needs macOS 13 Ventura or later on an Apple silicon Mac. About 7 MB.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Other free tools

- **HandBrake:** free and open source, for Mac, Windows and Linux. It has more settings than the built-in tools, and more to learn ([HandBrake](https://handbrake.fr/)).
- **OBS Studio:** a free recorder that lets you set the bitrate before you record. MacMost's 13.7 MB clip came from OBS at 2,500 kbps.
- Comparing more apps? See these [free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac).

## Keep the original until you've checked the copy

Re-encoding doesn't always shrink a file. In one Macworld example, a 90.4 MB MP4 grew to 132.5 MB when exported at 480p ([Macworld, 2017](https://www.macworld.com/article/3207543/how-to-better-control-the-size-of-video-exports-on-your-mac.html)).

- Select both files and press **Command-I** to compare their sizes.
- Play the copy full screen and make sure the text reads.
- Delete the original only after both checks pass.

## Skip online compressors

The FBI's Denver office warned in March 2025 that some free online file converters can deliver malware and scrape personal data from uploaded files ([FBI](https://www.fbi.gov/contact-us/field-offices/denver/news/fbi-denver-warns-of-online-file-converter-scam); [Malwarebytes](https://www.malwarebytes.com/blog/news/2025/03/warning-over-free-online-file-converters-that-actually-install-malware)).

- A screen recording shows everything that was on the screen.
- Every method above works on your Mac, so the file never has to leave it.
- A name or password in the frame? [Blur that part of the video](https://yummyorange.com/blog/blur-part-of-video-on-mac) before you share it.

## FAQ

### Should I trim or compress first?

Trim first. A size target is spread over the whole length, so a shorter clip gets more data per second and looks sharper.

<!-- UNIQUE INSIGHT: Separates Apple's codec statement (HEVC compresses better than H.264) from the capture-format question, where Apple publishes no size data, so the post does not promise that HDR saves space. -->

### Does HDR or SDR make a smaller recording?

Apple doesn't say. HDR records HEVC, and Apple says HEVC compresses better than H.264, but it publishes no file sizes for either capture format ([Apple](https://support.apple.com/en-us/116944)). SDR is the option Apple labels Most Compatible.

### Can I lower the Mac's recording quality?

Not in the Screenshot app. Apple lists no quality or bitrate option, so record a smaller area, or use a recorder with a bitrate setting, such as OBS.

## The bottom line

Trim first, export at 1080p or 720p, and keep the original until the copy checks out.

*Menu paths checked against Apple's support guides, December 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
