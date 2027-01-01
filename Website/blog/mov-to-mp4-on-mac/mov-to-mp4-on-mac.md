---
title: "How to Convert MOV to MP4 on a Mac: 5 Free Ways"
description: "Convert MOV to MP4 on a Mac for free: check the codec, rename H.264 files to .mp4, or re-encode HEVC videos with iMovie, QuickTime, Terminal or an app."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/mov-to-mp4-on-mac"
slug: "mov-to-mp4-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An open space grey MacBook Air on a plain white background."
tags: ["MOV to MP4", "Mac", "video conversion", "HEVC", "iPhone video"]
lastUpdated: "2026-12-05"
---

Check the codec before you convert anything. If Finder's Get Info lists **H.264**, rename the file from .mov to .mp4. Apple documents this, and the size and resolution stay the same ([Apple Support](https://support.apple.com/en-us/120755)). If it lists **HEVC**, re-encode the video to an H.264 MP4 with iMovie, QuickTime or a converter.

All five methods below are free and run on your Mac. Starting from MKV, WebM or AVI instead? See [how to convert other videos to MP4](https://yummyorange.com/blog/convert-video-to-mp4-on-mac).

> **Key Takeaways**
>
> - **Find the codec:** Finder > File > Get Info > More Info > Codecs.
> - **Renaming is lossless:** Apple says an H.264 MOV keeps its size and resolution.
> - **iPhone videos are often HEVC.** Renaming won't fix those. Re-encode them to H.264.
> - **QuickTime saves .mov only.** Our tip: export as H.264 there, then rename.
> - **Convert on your Mac:** the FBI has warned that some free online converters spread malware.

## Which method should you use?

Pick by codec first, then by how many files you have.

![A flowchart: read the Codecs line in Get Info. If it says H.264, rename the MOV to MP4 with no re-encoding. If it says HEVC or anything else, re-encode it to an H.264 MP4 with iMovie, QuickTime plus a rename, an app or FFmpeg.](codec-flowchart.svg)

| Method | Works on | Quality | Several files at once |
|---|---|---|---|
| 1. Rename in Finder | H.264 only | No loss | One at a time |
| 2. iMovie | HEVC or H.264 | Re-encoded | One at a time |
| 3. QuickTime, then rename | HEVC or H.264 | Re-encoded | One at a time |
| 4. Drag-and-drop app | HEVC or H.264 | H.264 + AAC: no loss. HEVC: re-encoded | Yes |
| 5. Terminal (FFmpeg) | HEVC or H.264 | No loss (copy) or re-encoded | Yes, with a loop |

## First, check the codec

Get Info shows which video codec sits inside the MOV, and that codec decides your method ([Apple Support](https://support.apple.com/en-us/120755)).

1. Select the video in Finder.
2. Choose **File > Get Info**.
3. Expand **More Info** and read the **Codecs** line.

- **H.264:** use Method 1.
- **HEVC or anything else:** use Methods 2 to 5.

## Method 1: Rename .mov to .mp4 (H.264 only)

For an H.264 MOV, Apple's instructions are simply to change the extension. Nothing gets re-encoded ([Apple Support](https://support.apple.com/en-us/120755)).

1. Control-click the video and choose **Rename**.
2. Change `.mov` at the end of the name to `.mp4`.
3. Click **Use .mp4**.

**Check:** the name now ends in .mp4.

- Don't see `.mov`? Turn on **Finder > Settings > Advanced > Show all filename extensions**.
- Renaming changes the file itself. Want to keep a .mov too? Duplicate it first with **File > Duplicate**.
- A website still rejects it? Apple's next step is iMovie (Method 2).

![Meme of a Shiba Inu dog yawning on a forest path, captioned: Me after re-encoding a huge MOV all afternoon. It was already H.264. I could have just renamed it.](meme-already-h264.jpg)

*Base photo: [“Picography-dog-yawning-1”](https://commons.wikimedia.org/wiki/File:Picography-dog-yawning-1.jpg) by Picography, [CC0](http://creativecommons.org/publicdomain/zero/1.0/deed.en), via Wikimedia Commons; caption added.*

## Method 2: Export an MP4 from iMovie

iMovie re-encodes the MOV, so it works on HEVC files too. Apple points to it for "devices, apps, or websites that don't support MOV files" ([Apple Support](https://support.apple.com/102371)).

1. Open iMovie and click **Create New > Movie**.
2. Click **Import** and choose your MOV.
3. Select the clip, then choose **Edit > Add to Movie** (or press E).
4. Click **Share > Export File** (or choose File > Share > File).
5. Pick a resolution and quality, then save.

**Check:** the exported file ends in .mp4.

- **Medium** or **Low** quality makes a smaller file ([Apple Support](https://support.apple.com/en-us/120755)).
- iMovie handles one movie at a time. For a pile of files, use Method 4 or 5.

## Method 3: Export from QuickTime, then rename

<!-- UNIQUE INSIGHT: Chains two Apple instructions (QuickTime's H.264 "Greater Compatibility" export and the H.264 rename rule) into one free route for HEVC files. Apple does not publish it as a single procedure, so the draft labels it as a tip. -->

"QuickTime Player doesn't export movies as MP4 videos," says Apple's own guide ([Apple Support](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)). It can export H.264, though, and an H.264 .mov can then be renamed.

1. Open the video in QuickTime Player.
2. Choose **File > Export As**, then 4K, 1080p, 720p or 480p.
3. Choose **Greater Compatibility** (H.264) and save.
4. Confirm that Get Info shows H.264, then rename the new file to .mp4 (Method 1).

- This is our tip, not an Apple procedure. It chains two Apple instructions.
- Export options missing? QuickTime shows none for copy-protected movies.

## Method 4: Drag and drop with a free app

YummyOrange, a free and open-source (MIT) Mac app, converts a MOV to MP4 in one drag. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Open the app from the menu bar.
2. Start dragging one or more videos.
3. Press **⇧ Shift**. The Convert wheel opens under the pointer.
4. Let go on **MP4**.

![A video is dragged on a Mac and the Convert wheel opens under the pointer, which rests on MP4, with MKV, WebM, AVI, WMV, GIF, MP3, M4A and WMA around it.](app-demo.gif)

**Check:** an .mp4 with the same name appears beside each original.

- H.264 MOVs with AAC sound are copied into the MP4 untouched, with no quality loss.
- HEVC videos become H.264 and lose a little quality.
- No ffmpeg install needed. If your Mac lacks it, the app downloads its own copy once (about 12 MB) from its website.
- Everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

Weighing other apps? See the roundup of [free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac).

## Method 5: Terminal (FFmpeg)

FFmpeg can copy H.264 video into an MP4 without re-encoding it. Its docs say stream copy "is very fast and there is no quality loss" ([FFmpeg documentation](https://ffmpeg.org/ffmpeg.html)).

FFmpeg isn't built into macOS. If you use Homebrew, install it with `brew install ffmpeg`.

One file:

```bash
ffmpeg -i input.mov -c copy output.mp4
```

A whole folder (type `cd ` with a space, drag the folder into Terminal, press Return, then run):

```bash
for f in *.mov; do ffmpeg -i "$f" -c copy "${f%.*}.mp4"; done
```

HEVC to H.264 (re-encodes, so it's slower):

```bash
ffmpeg -i input.mov -c:v libx264 -c:a aac output.mp4
```

**Check:** `ls *.mp4` lists the new files.

- `-c copy` keeps the codec, so an HEVC video stays HEVC.
- Files end in uppercase `.MOV`? Change `*.mov` to `*.MOV`.
- FFmpeg warns that stream copy "might not work in some cases". If it fails, use the re-encode line.

## Other free tools

- **HandBrake** (free, open source): exports MP4, MKV or WebM and always re-encodes. Handy for shrinking files or turning HEVC into H.264 ([HandBrake](https://handbrake.fr/)).
- **Finder Services:** Control-click the videos, choose **Services > Encode Selected Video Files**, and pick an H.264 setting ([Apple Support](https://support.apple.com/116944)). Apple doesn't say which file type comes out. If you get an H.264 .mov, rename it (Method 1).

## Do you need to convert at all?

Not always. Convert only when an app, site or device refuses the MOV.

- **YouTube:** accepts .MOV and .MP4 alike ([YouTube Help](https://support.google.com/youtube/troubleshooter/2888402?hl=en)).
- **Android:** the official format list names MP4, 3GP, MKV, WebM and TS for H.264 and HEVC video, but not MOV. Individual phones may play more ([Android Developers](https://developer.android.com/media/platform/supported-formats)).
- **Windows PCs:** the codec is usually the snag. Many PCs can't play HEVC, and an H.264 MP4 fixes it. More in [iPhone videos that won't play on Windows](https://yummyorange.com/blog/iphone-video-wont-play-on-windows).

## Does converting lose quality?

Only re-encoding can. Renaming and FFmpeg's stream copy leave the video data as it was.

- **Re-encoding** (iMovie, QuickTime, HandBrake, HEVC files in the app) builds a new video, and its settings decide size and detail.

<!-- UNIQUE INSIGHT: Applies Apple's HEVC-vs-H.264 compression statement to the conversion itself: an H.264 copy of an HEVC clip at similar quality may be larger than the original. -->

- **HEVC to H.264 can grow the file.** Apple says HEVC matches H.264's visual quality in less space ([Apple Support](https://support.apple.com/116944)), so the H.264 copy may come out bigger.
- **Need it smaller?** Pick Medium or Low in iMovie, or a lower resolution in QuickTime. Or see how to [email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac) and [shrink a screen recording](https://yummyorange.com/blog/reduce-screen-recording-size-on-mac).

## Why not use an online converter?

The FBI's Denver office warned in March 2025 that some free online file converters can deliver malware, including ransomware, and scrape personal data from uploaded files ([FBI](https://www.fbi.gov/contact-us/field-offices/denver/news/fbi-denver-warns-of-online-file-converter-scam)). [Malwarebytes](https://www.malwarebytes.com/blog/news/2025/03/warning-over-free-online-file-converters-that-actually-install-malware) reported the same warning.

Every method above runs on your Mac, so the video never has to leave it.

## FAQ

### Can I rename an HEVC MOV to MP4?

Apple recommends renaming only for H.264 files ([Apple Support](https://support.apple.com/en-us/120755)). An HEVC file with a .mp4 name is still HEVC, so a player that can't decode HEVC still won't play it. Re-encode it instead.

### Is MOV or MP4 better quality?

Neither. Both are containers, and quality comes from the codec and settings inside. MP4 (ISO/IEC 14496-14) is built on the ISO Base Media File Format, which the Library of Congress says is "largely based on" Apple's QuickTime format ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000079.shtml)).

### How do I stop my iPhone recording HEVC?

Open **Settings > Camera > Formats** and tap **Most Compatible**. New videos then record in H.264 ([Apple Support](https://support.apple.com/116944)), so Method 1's rename works on them. Videos you already shot stay HEVC, and new ones take more space.

## The bottom line

Read the Codecs line first: H.264 needs only a rename, and anything else needs a re-encode.

More video guides:

- [Trim a video on a Mac](https://yummyorange.com/blog/trim-video-on-mac)
- [Turn a video into a GIF](https://yummyorange.com/blog/video-to-gif-on-mac)
- [Convert a video to MP3](https://yummyorange.com/blog/video-to-mp3-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
