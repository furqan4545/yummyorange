---
title: "How to Convert MKV to MP4 on a Mac (Plus WebM and AVI)"
description: "Renaming won't work and QuickTime can't save MP4. Convert MKV, WebM or AVI to MP4 on a Mac for free with a drag-and-drop app, HandBrake, VLC or FFmpeg."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/convert-video-to-mp4-on-mac"
slug: "convert-video-to-mp4-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "Top-down view of a MacBook Pro on a wooden desk with a coffee cup, a phone, a notebook and letter blocks spelling DREAM."
tags: ["MKV to MP4", "WebM", "AVI", "Mac", "video conversion", "HandBrake"]
lastUpdated: "2026-12-05"
---

To convert MKV to MP4 on a Mac, use a converter. Renaming the file changes only its name, and Apple says "QuickTime Player doesn't export movies as MP4 videos" ([Apple Support](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)). The four free methods below run on your Mac and handle WebM and AVI too.

If the MKV holds H.264 video with AAC sound, a converter can copy it into an MP4 in seconds with no quality loss. Anything else, WebM included, needs a re-encode to H.264. Starting from a MOV? See [how to convert MOV to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac). Other file types? [Convert any file on your Mac](https://yummyorange.com/blog/convert-files-on-mac).

> **Key Takeaways**
>
> - **Renaming doesn't convert.** MKV and WebM use the Matroska structure; MP4 uses an ISO one.
> - **QuickTime can't do it.** It exports .mov files only.
> - **H.264 + AAC inside? Copy it.** A remux takes seconds and loses no quality.
> - **WebM needs a re-encode** to become H.264, because its video is VP8 or VP9.
> - **Convert offline.** The FBI warned in 2025 that some free online converters can install malware.

## Which method should you use?

Want no quality loss? Pick a method that copies H.264 video: the drag-and-drop app or FFmpeg. Want a smaller file? HandBrake re-encodes with settings you choose.

| Method | Quality | Best for |
|---|---|---|
| 1. Drag-and-drop app | H.264 + AAC: no loss. Others: re-encoded | Most people, several files at once |
| 2. HandBrake | Always re-encoded | Shrinking big files, choosing settings |
| 3. VLC | Always re-encoded | You already have VLC |
| 4. Terminal (FFmpeg) | Copy: no loss. Or re-encode | Folders of files, if you know Terminal |

## Method 1: Drag and drop with a free app

YummyOrange, a free and open-source (MIT) Mac app, turns MKV, WebM, AVI and other videos into MP4 in one drag. Disclosure: we make it.

1. Open the app from the menu bar.
2. Start dragging one or more videos.
3. Press **⇧ Shift**. The Convert wheel opens under the pointer.
4. Let go on **MP4**.

![An MKV video is dragged on a Mac and the Convert wheel opens under the pointer, which rests on MP4, with MOV, WebM, AVI, WMV, GIF, MP3, M4A and WMA around it.](app-demo.gif)

**Check:** a file named name.mp4 appears beside each original.

- H.264 video with AAC sound (common in MKV) is copied: seconds, no loss.
- HEVC, VP9, AV1 and others are re-encoded to H.264. AV1 needs an M3 Mac or later, or full ffmpeg installed.
- Resolution and frame rate stay the same.
- Also converts WMV, FLV, MPG, M4V, 3GP, MOV, VOB, TS, MTS and M2TS.
- Everything runs on your Mac. Nothing is uploaded.
- Needs macOS 13 Ventura or later on an Apple silicon Mac. About 7 MB.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange). Comparing apps? See these [free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac).

## Method 2: HandBrake

HandBrake is a free, open-source video converter. Version 1.11.2 came out on 7 June 2026, and its download page lists macOS 10.13 and later ([HandBrake](https://handbrake.fr/downloads.php); [GitHub](https://github.com/HandBrake/HandBrake/releases)).

1. Download HandBrake from handbrake.fr and open it.
2. Click **Open Source** and choose your video.
3. Pick a preset, such as **Fast 1080p30**.
4. On the **Summary** tab, set **Format** to **MP4**.
5. Check the file name and folder at the bottom of the window, then click **Start**.

**Check:** the new .mp4 shows up in the folder you chose.

- **Always re-encodes,** so it takes a while and loses some quality. It can also export MKV or WebM.
- **The preset name is the output:** Fast 1080p30 makes 1080p video at up to 30 frames a second. Match it to your video.
- **Protected videos won't work:** HandBrake doesn't get around copy protection or DRM ([HandBrake docs](https://github.com/HandBrake/handbrake-docs/blob/master/source/docs/en/1.7.0/workflow/open-video-source.markdown)).

## Method 3: VLC

VLC, the free media player, can save a copy as MP4. It isn't built into macOS: download it from [videolan.org](https://www.videolan.org).

1. Open VLC and choose **File > Convert / Stream**.
2. Drag your video into the window.
3. Pick the profile **Video - H.264 + MP3 (MP4)**.
4. Click **Save as File**, choose a name and folder, then start the conversion.

**Check:** the new file ends in .mp4.

- VLC re-encodes the video to H.264 and the sound to MP3, as the profile name says.
- These steps follow a 2018 [How-To Geek walkthrough](https://www.howtogeek.com/361973/how-to-convert-mkv-videos-to-mp4/) with Mac screenshots. Newer VLC versions may label things differently.

## Method 4: Terminal (FFmpeg)

FFmpeg can copy the video and sound into an MP4 without re-encoding. Its docs say stream copy is "very fast and there is no quality loss" ([FFmpeg documentation](https://ffmpeg.org/ffmpeg.html)).

FFmpeg isn't built into macOS. If you use Homebrew, install it with `brew install ffmpeg`.

One file:

```bash
ffmpeg -i input.mkv -c copy output.mp4
```

A whole folder (type `cd ` with a space, drag the folder into Terminal, press Return, then run):

```bash
for f in *.mkv; do ffmpeg -i "$f" -c copy "${f%.*}.mp4"; done
```

WebM, or any file the copy fails on (re-encodes to H.264 with AAC sound):

```bash
ffmpeg -i input.webm -c:v libx264 -c:a aac output.mp4
```

**Check:** `ls *.mp4` lists the new files.

- `-c copy` keeps the codecs, so a WebM copied this way is still VP8 or VP9 inside.
- FFmpeg's docs warn that stream copy "might not work" when the target container needs information the source lacks. If it fails, use the re-encode line.
- Error about a subtitle stream? Add `-sn` before the output name to leave subtitles out.

## Why renaming, QuickTime or iMovie won't work

Double-click an MKV and QuickTime Player may refuse it. For formats a Mac can't open, Apple's advice is to find "a different app that supports the file's format" ([Apple Support](https://support.apple.com/102644)).

### Renaming .mkv to .mp4

Renaming changes the name, not the file. Inside, it's still an MKV.

<!-- UNIQUE INSIGHT: Puts MKV, WebM, AVI and MP4 side by side by container family (Matroska/EBML, RIFF, ISO Base Media File Format) to show why Apple's H.264 MOV rename trick cannot carry over. Synthesis of RFC 9559, the WebM Project, Microsoft Learn, the Library of Congress and Apple Support 120755; the December 2026 research packet found no ranking page covering all three formats together. -->

- **MKV** is Matroska, a container format built on EBML and published by the IETF as [RFC 9559](https://www.rfc-editor.org/info/rfc9559) (October 2024). It's a container, not a codec.
- **WebM** is based on Matroska and carries VP8 or VP9 video with Vorbis or Opus sound ([WebM Project](https://www.webmproject.org/about/)).
- **AVI** is Microsoft's older RIFF-based format, first specified in 1992 ([Microsoft Learn](https://learn.microsoft.com/en-us/windows/win32/directshow/avi-riff-file-reference); [Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000059.shtml)).
- **MP4** is ISO/IEC 14496-14, built on the ISO Base Media File Format ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000155.shtml)).

Apple documents the rename trick only for MOV files with H.264 video, and points everything else to iMovie ([Apple Support](https://support.apple.com/en-us/120755)).

![Meme of a dog tilting its head in confusion, captioned: Renamed movie.mkv to movie.mp4. Why won't it play?](meme-head-tilt-mkv.jpg)

*Base photo: [“Dog body language new sound tilting head”](https://commons.wikimedia.org/wiki/File:Dog_body_language_new_sound_tilting_head.jpg) by Gopal Aggarwal, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

### QuickTime Player

QuickTime's **File > Export As** offers 4K, 1080p, 720p, 480p and Audio Only. Every option saves a .mov with H.264 or HEVC video ([Apple QuickTime guide](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)).

### iMovie and Finder

- **iMovie:** Apple documents its MP4 export route for MOV files, not MKV or WebM ([Apple Support](https://support.apple.com/en-us/120755)).
- **Finder's Encode Selected Video Files:** offers only a resolution and a quality-or-compatibility choice. Apple doesn't say it accepts MKV, WebM or AVI ([Apple QuickTime guide](https://support.apple.com/guide/quicktime-player/qtp797f6599f/mac)).

## Does converting lose quality?

Only re-encoding does. A remux copies the video and sound into the new container untouched, which FFmpeg's docs describe as "very fast" with "no quality loss" ([FFmpeg documentation](https://ffmpeg.org/ffmpeg.html)).

| | Speed | Quality | File size | Your video |
|---|---|---|---|---|
| **Remux** (copy) | Seconds | Unchanged | About the same | Stays on your Mac |
| **Re-encode** | Slower | Some loss | Can shrink | Stays on your Mac |
| **Online converter** | Upload, wait, download | Depends on the site | Depends on the site | Uploaded to someone else's server |

- A remux needs codecs that MP4 can carry. H.264 video with AAC sound, common in MKV, works.
- Need it smaller? In the app, press **⌘ Command** while dragging and let go on **Compress** (at most 1080p) or **Compress to…** (a size in MB). See also how to [email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac) or [compress a video for Discord](https://yummyorange.com/blog/compress-video-for-discord-on-mac).

## Will subtitles and extra audio tracks carry over?

Text subtitles can. Picture subtitles can't: HandBrake's docs say MP4 can't carry Blu-ray PGS subtitles as a separate track, so you either burn one track into the picture or keep the MKV ([HandBrake docs](https://github.com/HandBrake/handbrake-docs/blob/master/source/docs/en/1.9.0/advanced/subtitles.markdown)).

- **Subtitles in the app:** text subtitles (SRT, ASS, WebVTT) are kept. Picture subtitles (PGS, DVD) are left out.
- **Audio tracks in the app:** every track is kept when the video is copied, and only the first when it's re-encoded.

## Skip online converters

The FBI's Denver office warned in March 2025 that some free online file converters, including MP3 and MP4 downloader tools, can install malware and steal data from uploaded files ([FBI](https://www.fbi.gov/contact-us/field-offices/denver/news/fbi-denver-warns-of-online-file-converter-scam)). [Malwarebytes](https://www.malwarebytes.com/blog/news/2025/03/warning-over-free-online-file-converters-that-actually-install-malware) reported the same warning.

All four methods above work on your Mac, so the video never leaves it.

## FAQ

### Is MKV better quality than MP4?

Neither is. Both are containers ([RFC 9559](https://www.rfc-editor.org/info/rfc9559); [Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000155.shtml)), so the codec and its settings decide quality. An H.264 video copied from MKV into MP4 looks exactly the same.

### What if macOS won't open a converter I downloaded?

For apps from outside the App Store, Apple's route is **System Settings > Privacy & Security > Open Anyway**, and only for apps from sources you trust ([Apple Support](https://support.apple.com/en-us/102445)). Download HandBrake only from handbrake.fr and VLC only from videolan.org.

### Can I convert MP4 to MKV, WebM or AVI?

Yes. The app's Convert wheel also offers MOV or MKV (H.264 with AAC), WebM (VP9 with Opus, for the web) and AVI or WMV for old players. HandBrake exports MKV and WebM too.

## The bottom line

Copy H.264 MKVs into MP4 without loss, re-encode WebM and the rest, and keep your videos off upload sites.

More video guides:

- [Trim a video on a Mac](https://yummyorange.com/blog/trim-video-on-mac)
- [Turn a video into a GIF](https://yummyorange.com/blog/video-to-gif-on-mac)
- [Convert a video to MP3](https://yummyorange.com/blog/video-to-mp3-on-mac)

*Written by the team that makes the app in Method 1. Apple support pages, HandBrake's download page and FFmpeg's documentation checked in December 2026; the VLC steps follow a 2018 walkthrough.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
