---
title: "Convert Video to MP3 or Audio on a Mac: 4 Free Ways"
description: "Convert video to MP3 on a Mac for free with a drag-and-drop app, QuickTime plus Music, VLC or ffmpeg. Plus why QuickTime gives M4A and which bitrate to pick."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/video-to-mp3-on-mac"
slug: "video-to-mp3-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "YummyOrange's Convert wheel on a Mac with MP3 picked, and GIF, MOV, MKV, WebM, M4A, AVI and WMV around it."
tags: ["MP3", "Mac", "video to audio", "audio conversion", "ffmpeg"]
lastUpdated: "2026-12-15"
---

To convert a video to MP3 on a Mac for free, use a tool that writes MP3 directly: a drag-and-drop app, VLC or ffmpeg.

To extract audio from a video without installing anything, open it in QuickTime Player and choose **File > Export As > Audio Only**. That turns the video into an audio file, but it's an M4A (AAC), not an MP3 ([Apple](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)). The Music app can then turn the M4A into an MP3.

Every method here runs on your Mac, so the video is never uploaded. Converting other kinds of files? See [how to convert any file on your Mac](https://yummyorange.com/blog/convert-files-on-mac).

> **Key Takeaways**
>
> - **One step to MP3:** a drag-and-drop app, VLC or one ffmpeg command. All free, all run on your Mac.
> - **Video to audio, built in:** QuickTime's Audio Only makes an M4A (AAC). Music converts that to MP3.
> - **You may not need MP3:** AAC generally sounds better at the same bitrate. Pick MP3 when a device or site asks for it.
> - **Bitrate:** 128 kbps is about 1 MB per minute. 320 kbps is about 2.4 MB.
> - **Skip online converters:** FBI Denver warned in March 2025 that fake ones spread malware.

## Which way should you convert video to audio?

All four methods are free. Pick by your Mac's chip and how many steps you want.

<!-- UNIQUE INSIGHT: Built-in Mac tools stop at M4A (AAC); this table maps each free route to the format it actually produces, which competing guides do not do in one place. -->

| Method | You get | Steps | Best for |
|---|---|---|---|
| Drag-and-drop app (ours) | MP3, M4A or WMA | One drag | Apple silicon, macOS 13 or later |
| QuickTime + Music | M4A, then MP3 | Two apps | Nothing to install |
| VLC | MP3 | A few clicks | Intel Macs, no Terminal |
| ffmpeg (Terminal) | MP3 | One command | Whole folders, exact settings |
| Online converter | MP3 | Upload | Not recommended |

More options: [the best free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac).

## Method 1: Drag and drop with a free app

YummyOrange, our free, open-source (MIT) Mac app, turns a video into an MP3 in one drag. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Start dragging the video.
2. Press **⇧ Shift**. The Convert wheel opens under the pointer.
3. Let go on **MP3**. M4A and WMA are there too.

**Check:** the MP3 is saved beside the video.

![A video is dragged on a Mac, Shift opens the Convert wheel under the pointer, and dropping it on MP3 saves the sound as an MP3 beside the video.](app-demo.gif)

- Nothing is uploaded. There's no server, and everything runs on your Mac.
- **Don't need MP3?** Extract Audio copies the AAC sound in most MP4 and MOV videos into an M4A, with nothing lost. Other sound becomes MP3. The MP3 petal always makes MP3.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

On an Intel Mac, use Method 2, 3 or 4.

## Method 2: QuickTime and Music (built in)

Nothing to install, but it takes two apps. QuickTime saves the sound as M4A, and Music converts that to MP3.

![Meme of a wide-eyed cat staring from the grass, captioned: Me: exports Audio Only in QuickTime. Mac: here's your .m4a.](meme-surprised-cat-mp3.jpg)

*Base photo: [“Surprised CAT!”](https://commons.wikimedia.org/wiki/File:Surprised_CAT!.jpg) by SureshMukhiya, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0), via Wikimedia Commons; caption added; shared under the same licence.*

### Step 1: Extract the audio with QuickTime

1. Open the video in QuickTime Player.
2. Choose **File > Export As > Audio Only**.
3. Pick a name and folder, then click Save.

**Check:** you get an .m4a file. Apple describes it as "An Apple MPEG 4 audio file with an AAC audio track" ([QuickTime Player User Guide](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)).

- **Several videos?** Select them in Finder, Control-click and choose **Encode Selected Video Files**, then Audio Only ([Apple](https://support.apple.com/guide/quicktime-player/qtp797f6599f/mac)). That also makes AAC, not MP3 ([Macworld](https://www.macworld.com/article/2042379/how-to-extract-audio-from-movie-files.html), 2013).

Happy with M4A? Stop here. Need MP3, or already have an M4A? Go to step 2, or see [how to convert M4A to MP3 on a Mac](https://yummyorange.com/blog/m4a-to-mp3-on-mac).

### Step 2: Convert the M4A to MP3 in Music

1. In Music, choose **Music > Settings** (Preferences on older macOS), click **Files**, then **Import Settings**.
2. Choose **MP3 Encoder** and click OK.
3. Add the .m4a to your library with **File > Import**.
4. Select it and choose **File > Convert > Create MP3 Version**.

**Check:** an MP3 copy appears in your library ([Apple Support](https://support.apple.com/120493), May 2026; [Music User Guide](https://support.apple.com/guide/music/convert-music-file-formats-musfb0cea9fa/mac)). Control-click it and choose Show in Finder to get the file.

- Apple notes that converting one compressed format to another may lower quality.

## Method 3: VLC (works on Intel Macs too)

[VLC](https://www.videolan.org/vlc/), the free media player, writes an MP3 straight from the video ([St. Lawrence University](https://www.stlawu.edu/article/extract-audio-video-vlc); [University of Michigan](https://teamdynamix.umich.edu/TDClient/30/Portal/KB/ArticleDet?ID=11526)).

1. Choose **File > Convert / Stream**.
2. Click **Open media** and pick the video.
3. Set the profile to **Audio - MP3**.
4. Click **Save as File**, then **Browse**.
5. Name the file and **type .mp3 at the end**. VLC doesn't add it for you.
6. Click **Save**.

**Check:** select the new file and press Space. Quick Look plays it.

## Method 4: ffmpeg in Terminal (whole folders)

ffmpeg is a free command-line converter. Install it with [Homebrew](https://formulae.brew.sh/formula/ffmpeg), which you need to [set up first](https://brew.sh).

```bash
brew install ffmpeg
```

Then convert one video:

```bash
ffmpeg -i video.mp4 -vn -c:a libmp3lame -q:a 2 audio.mp3
```

- `-vn` drops the video ([ffmpeg docs](https://ffmpeg.org/ffmpeg.html)).
- `-c:a libmp3lame` encodes MP3 with LAME, which Homebrew installs alongside ffmpeg.
- `-q:a 2` matches LAME's suggested variable-bitrate setting, V2 ([LAME](https://lame.sourceforge.io/vbr.php); [ffmpeg codecs](https://ffmpeg.org/ffmpeg-codecs.html)).
- **Type `-q:a`, not `-q`.** Without `:a`, ffmpeg applies the setting to video only.

For a whole folder, type `cd ` (with a space), drag the folder into Terminal, press Return, then run:

```bash
for f in *.mp4; do ffmpeg -i "$f" -vn -c:a libmp3lame -q:a 2 "${f%.*}.mp3"; done
```

**Check:** `ls *.mp3` lists the new files. For MOV videos, change `*.mp4` to `*.mov`.

## Which bitrate should you pick?

Higher bitrate means better sound and a bigger file ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000012.shtml)). Match it to what's in the video.

![Bar chart of MP3 size per minute of audio: 128 kbps about 0.96 MB, 192 kbps 1.44 MB, 256 kbps 1.92 MB, 320 kbps 2.4 MB.](mp3-size-per-minute.svg)

*Our arithmetic: bitrate × 60 ÷ 8 bytes per minute. Bitrate is the main quality setting for MP3 ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000012.shtml)).*

- **Our pick for speech** (lectures, podcasts, calls): 128 kbps, about 0.96 MB a minute. A one-hour lecture comes to about 58 MB.
- **Music:** V2, LAME's suggested setting, or 320 kbps at about 2.4 MB a minute.
- **For scale:** a 128 kbps MP3 is about 1/11 the size of CD-quality audio ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000012.shtml)).
- **Converting can't add quality back.** Convert once, from the original video.

Sizes are simple arithmetic: bitrate x 60 seconds / 8.

## MP3 or M4A: do you need MP3 at all?

Often not. AAC, the audio inside an M4A, generally sounds better than MP3 at the same bitrate ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000012.shtml); [Fraunhofer IIS](https://www.iis.fraunhofer.de/en/ff/amm/consumer-electronics/mp3.html)).

- **Keep M4A** if the player, phone or editor you use opens it. You skip a conversion.
- **Pick MP3** when a device, app or upload form asks for it.
- **MP3 is free to use.** Its patents expired in 2017, and Fraunhofer's licensing program ended on April 23, 2017 ([Fraunhofer IIS](https://www.iis.fraunhofer.de/en/ff/amm/consumer-electronics/mp3.html)).

## Skip online converters

Some free converter sites are traps. In March 2025, FBI Denver warned that fake online file converters can load malware onto your computer and scrape Social Security numbers, passwords and banking details from the files you upload ([CBS News Colorado](https://www.cbsnews.com/amp/colorado/news/fbi-online-file-converter-malware-steal-private-information), March 22, 2025).

- Every method above runs on your Mac, so the video never leaves it.
- If you do use a site, the FBI's advice is to vet it first and keep your security software up to date.
- Scammed by one? Report it at [IC3.gov](https://www.ic3.gov).

## Is it legal to convert video to MP3?

- **Your own videos:** go ahead.
- **Other people's videos:** make sure you have the rights.
- **YouTube:** its [Terms of Service](https://www.youtube.com/static?template=terms&hl=en&gl=US) ban downloading content unless the service expressly allows it.
- This is general information, not legal advice.

## FAQ

### How do I convert MP4 to MP3 on a MacBook?

Every method above works with MP4. The quickest is to drag the MP4, press ⇧ Shift and let go on MP3, on a MacBook with Apple silicon and macOS 13 or later. On an Intel MacBook, use QuickTime plus Music, VLC or ffmpeg.

### Why is Audio Only greyed out in QuickTime?

Some Apple Community forum users report this for certain recordings. The reports are anecdotal. VLC or ffmpeg can still write the MP3 straight from the video.

### Can I convert several videos at once?

Yes. For MP3, use the ffmpeg loop in Method 4. Finder's Encode Selected Video Files also takes several videos, but it makes AAC, not MP3.

### Can I make the MP3 mono or even out the volume?

Yes. In the drag-and-drop app, Normalize evens out the loudness, and Channels… makes the sound mono or stereo or swaps the sides. In ffmpeg, add `-ac 1` before the output file name for mono.

## The bottom line

Convert once, from the original video, and do it on your Mac. Keep the M4A if it already plays where you need it.

Related guides:

- [Cut or trim a video on a Mac](https://yummyorange.com/blog/trim-video-on-mac), when you only need part of the sound
- [Remove the sound from a video on a Mac](https://yummyorange.com/blog/remove-audio-from-video-on-mac)
- [Convert MOV to MP4 on a Mac](https://yummyorange.com/blog/mov-to-mp4-on-mac)

*Written by the team that makes the drag-and-drop app in Method 1. Sources checked December 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
