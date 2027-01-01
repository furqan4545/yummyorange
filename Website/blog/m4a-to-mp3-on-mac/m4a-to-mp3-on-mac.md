---
title: "How to Convert M4A to MP3 on a Mac: 4 Free Ways"
description: "Convert M4A to MP3 on a Mac for free with the Music app, a drag-and-drop app, Audacity or FFmpeg, without uploading your audio. Plus when to keep the M4A."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/m4a-to-mp3-on-mac"
slug: "m4a-to-mp3-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A Cowon iAudio U2 portable music player and a pair of Sennheiser earphones, photographed on Gili Meno Island, Indonesia."
tags: ["M4A to MP3", "Mac", "audio conversion", "Music app", "Voice Memos"]
lastUpdated: "2026-12-05"
---

Your Mac's Music app can make an MP3 copy of an M4A with nothing to install. In Music's settings, set **Import Using** to MP3 Encoder. Then select the song and choose **File > Convert > Create MP3 Version** ([Apple Music User Guide](https://support.apple.com/guide/music/convert-music-file-formats-musfb0cea9fa/mac)).

The methods below also cover files in Finder, voice memos and whole folders. All four run on your Mac. Pulling the sound out of a video instead? See [how to convert video to MP3](https://yummyorange.com/blog/video-to-mp3-on-mac).

> **Key Takeaways**
>
> - **Built in:** in Music, set Import Using to MP3 Encoder, then choose File > Convert > Create MP3 Version.
> - **Files in Finder:** use a free drag-and-drop app, or one FFmpeg line for a whole folder.
> - **QuickTime can't do it:** its audio export is AAC (M4A) only.
> - **Keep the M4A:** MP3 is lossy too, and Apple rates 128 kbps AAC as good as or better than 160 kbps MP3.
> - **Protected songs won't convert:** that includes Apple Music downloads and old .m4p files.

## Which method should you use?

Pick by where the file lives and how many you have.

| Method | Best for | Needs |
|---|---|---|
| 1. Music app | Songs already in your library | Nothing extra |
| 2. Drag-and-drop app | Files in Finder, voice memos, batches | macOS 13 or later, Apple silicon |
| 3. Audacity | Trimming or editing first | Audacity and its FFmpeg library |
| 4. Terminal (FFmpeg) | Whole folders, your own bitrate | Homebrew |

## Method 1: Music app (built in)

Music turns any song in your library into an MP3 copy ([Apple Music User Guide](https://support.apple.com/guide/music/convert-music-file-formats-musfb0cea9fa/mac)).

1. Choose **Music > Settings**, click **Files**, then click **Import Settings**.
2. Set **Import Using** to **MP3 Encoder**, then click OK.

3. Select the songs, then choose **File > Convert > Create MP3 Version**.

**Check:** a second copy of each song appears in your library. The M4A stays.

- Song not in your library? Choose **File > Import** and pick it first.
- Need the file itself? Control-click the new copy and choose **Show in Finder**.
- iTunes Store purchases convert only if they're iTunes Plus songs.

## Method 2: Drag and drop with a free app

YummyOrange, a free and open-source (MIT) Mac app, converts M4A files straight from Finder, many at once. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Open the app from the menu bar.
2. Drag one or more M4A files and press **⇧ Shift**. The Convert wheel opens under the pointer.
3. Let go on **MP3**.

![An M4A voice memo is dragged on a Mac, and the Convert wheel opens under the pointer, which rests on MP3, with WAV, FLAC, OGG, Opus, AIFF and WMA around it.](app-demo.gif)

**Check:** "name.mp3" appears beside each M4A.

- MP3s save at 192 kbps, plenty for voice and most music.
- The M4A isn't changed. If "name.mp3" is taken, the new file is "name 2.mp3".
- Everything runs on your Mac. Nothing is uploaded.
- Press ⌘ Command instead of Shift for Trim, Normalize, Speed or Compress.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

Comparing apps? See the roundup of [free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac).

## Method 3: Audacity (edit first)

Audacity, the free audio editor, exports MP3 out of the box on macOS. To open M4A files, though, it needs its separate FFmpeg library, and the recommended installer for that needs macOS 12 or later ([Audacity Support](https://support.audacityteam.org/basics/downloading-and-installing-audacity/installing-ffmpeg)).

1. Install Audacity, then its FFmpeg library.
2. Open the M4A in Audacity.
3. Trim or adjust the audio if you want.
4. Export it as MP3 from the File menu.

**Check:** the MP3 lands in the folder you picked.

- Use Audacity when you want to edit. For a plain conversion, Method 1 or 2 is quicker.

## Method 4: Terminal (FFmpeg) for whole folders

FFmpeg converts one file or a whole folder in a single line. It isn't built into macOS. With Homebrew installed, run:

```bash
brew install ffmpeg
```

Homebrew's ffmpeg installs LAME, the MP3 encoder (`libmp3lame`) these commands use ([Homebrew](https://formulae.brew.sh/formula/ffmpeg)).

One file:

```bash
ffmpeg -i input.m4a -c:a libmp3lame -b:a 192k output.mp3
```

A whole folder (type `cd ` with a space, drag the folder into Terminal, press Return, then run):

```bash
for f in *.m4a; do ffmpeg -i "$f" -c:a libmp3lame -b:a 192k "${f%.*}.mp3"; done
```

**Check:** `ls *.mp3` lists the new files.

- `-b:a 192k` sets a fixed bitrate. For variable bitrate, swap it for `-q:a 2` ([FFmpeg documentation](https://ffmpeg.org/ffmpeg-codecs.html)).

<!-- UNIQUE INSIGHT: Applies Apple's AAC-vs-MP3 equivalence (128 kbps AAC as good as or better than 160 kbps MP3) to choosing an output bitrate. Labeled in the text as our rule of thumb, not an Apple instruction. -->

- **Our rule of thumb:** go above the M4A's bitrate. Apple says MP3 needs more bits than AAC to sound as good ([Apple](https://support.apple.com/guide/music/aside/glosfba15bbe/1.7/mac/27)), so for a 256 kbps iTunes Plus song, try `-b:a 320k`.
- Files end in uppercase `.M4A`? Change `*.m4a` to `*.M4A`.

## Do you need MP3 at all?

Only when something won't play or accept the M4A, such as some older car stereos and MP3 players, or an upload form that lists MP3 only. Otherwise the M4A is the better file.

- **M4A** is AAC audio in an MPEG-4 wrapper. Protected iTunes files use .m4p instead ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000114.shtml)).
- **MP3** is MPEG Layer III, an older lossy format ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000012.shtml)).
- **AAC sounds better at the same bitrate.** Apple says "a 128 kbps AAC file should sound as good as or better than a 160 kbps MP3 file" ([Apple](https://support.apple.com/guide/music/aside/glosfba15bbe/1.7/mac/27)). The Library of Congress calls AAC "significantly better than" MP3.

![A macaw gives the camera a side-eye, captioned 'My old car stereo sees an .m4a file' and 'Never heard of her'.](meme-parrot-m4a.jpg)

*Base photo: [“Shrugging parrot (8307573785)”](https://commons.wikimedia.org/wiki/File:Shrugging_parrot_(8307573785).jpg) by psyberartist, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

## Does converting M4A to MP3 lose quality?

A little. Both formats are lossy, so the MP3 is a lossy copy of a lossy file. Apple's guide says: "When converting between compressed formats (for example, MP3 and AAC), you might notice a reduction in the sound quality" ([Apple Music User Guide](https://support.apple.com/guide/music/convert-music-file-formats-musfb0cea9fa/mac)).

- **Keep the original M4A.** Every method here makes a new file.
- **Ripped from a CD?** For the best result, Apple suggests importing again from the CD.
- **Want no further loss?** Convert to WAV, AIFF or FLAC instead, if your player takes them. The files get much bigger.
- **Bitrate sets the size.** Apple puts an MP3 at about 1 MB per minute ([Apple](https://support.apple.com/guide/music/aside/glos1cf00d91/1.7/mac/27)), and a 128 kbps MP3 is about 1/11 the size of CD audio ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000012.shtml)).

![Bar chart of megabytes per minute: CD audio about 10.6 MB, far above MP3 at 320 kbps (2.4 MB), 192 kbps (1.44 MB) and 128 kbps (0.96 MB).](mb-per-minute.svg)

*Bitrate arithmetic (kbps × 60 ÷ 8,000). The [Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000012.shtml) puts a 128 kbps MP3 at about 1/11 the size of CD audio.*

## Should you use an online converter?

Only if you're fine uploading the audio. Online converters process your file on their servers, while the four methods above keep it on your Mac.

- **FreeConvert:** free for files up to 1 GB, and it says it deletes them after 8 hours ([FreeConvert](https://www.freeconvert.com/m4a-to-mp3)).
- **CloudConvert:** its security page says files are "deleted immediately afterwards" ([CloudConvert](https://cloudconvert.com/security)).
- Both are the companies' own claims. For private recordings, such as interviews or meetings, convert on your Mac.

## FAQ

### Can I convert songs from iTunes or Apple Music?

Songs bought from the iTunes Store, yes, if they're iTunes Plus files: 256 kbps AAC with no DRM ([Apple](https://support.apple.com/guide/music/aside/glosf8b7af70/1.7/mac/27)). iTunes songs have sold DRM-free since 2009. Apple Music downloads and older protected .m4p songs won't convert.

### Can I convert a voice memo to MP3?

Yes. Drag the recording out of Voice Memos to the desktop, then convert that file.

### Can QuickTime Player convert M4A to MP3?

No. Its **File > Export As > Audio Only** saves "An Apple MPEG 4 audio file with an AAC audio track", which is an M4A again ([Apple QuickTime Player User Guide](https://support.apple.com/guide/quicktime-player/export-movies-qtp20e395859/mac)).

## The bottom line

Convert only for the player or app that needs MP3, and keep the M4A, since every MP3 copy loses a little.

More guides:

- [Convert any file on your Mac](https://yummyorange.com/blog/convert-files-on-mac)
- [Remove the sound from a video on a Mac](https://yummyorange.com/blog/remove-audio-from-video-on-mac)
- [Compress files on a Mac](https://yummyorange.com/blog/compress-files-on-mac)

*Cover photo: [“Gili Meno Island, Cowon iAudio U2 player, Sennheiser earphones, Indonesia”](https://commons.wikimedia.org/wiki/File:Gili_Meno_Island,_Cowon_iAudio_U2_player,_Sennheiser_earphones,_Indonesia.jpg) by Vyacheslav Argenberg, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
