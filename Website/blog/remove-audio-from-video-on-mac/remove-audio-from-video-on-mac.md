---
title: "How to Remove Audio from a Video on a Mac: 4 Free Ways"
description: "Remove audio from a video on a Mac with QuickTime, iMovie, a free drag-and-drop app or one ffmpeg command, and see which ways keep MP4 and full quality."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/remove-audio-from-video-on-mac"
slug: "remove-audio-from-video-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A film clapperboard, the tool used to sync a video's picture with its separate sound track."
tags: ["remove audio", "mute video", "Mac", "QuickTime Player", "iMovie", "ffmpeg"]
lastUpdated: "2026-12-05"
---

Your Mac can remove the sound from a video with nothing to install. Open the video in QuickTime Player, choose **Edit > Remove Audio**, then **File > Export As** ([Apple](https://support.apple.com/guide/quicktime-player/remove-audio-or-video-qtp5a44f7279/mac)). The catch is that QuickTime only saves .mov files.

> **Key Takeaways**
>
> - **Built in:** QuickTime removes all the sound but exports .mov only.
> - **Keep MP4 and full quality:** copy the picture without re-encoding, using a free drag-and-drop app or `ffmpeg -c copy -an`.
> - **Photos for Mac:** Apple's guide to editing videos in Photos lists no mute option.
> - **Smaller file? Barely.** At YouTube's recommended 1080p rates, sound is under 5% of the data.
> - **Stay off upload sites:** the FBI has warned about malware in free online file converters.

## Which way should you use?

All four are free and run on your Mac.

| Method | Best for | Saves as | Quality loss | Needs |
|---|---|---|---|---|
| QuickTime Player | One video, nothing to install | .mov only | Not documented | Built in |
| Drag-and-drop app | Several videos, keeping MP4 | Same format as the original | None, picture copied | macOS 13+, Apple silicon, about 7 MB |
| iMovie | A clip you're already editing | A new export (you set resolution and quality) | Not documented | Free, 3.6 GB download |
| Terminal (ffmpeg) | Command-line users | Same format, if you keep the extension | None with `-c copy` | Homebrew and ffmpeg |

## Method 1: QuickTime Player (built in)

QuickTime Player comes with macOS. Use it for a one-off when a .mov file is fine.

1. Open the video in QuickTime Player.
2. Choose **Edit > Remove Audio**. Apple's wording: "Your file is now video only."
3. Choose **File > Export As** and pick a resolution: 4K, 1080p, 720p or 480p.
4. For 4K or 1080p, choose **Greater Compatibility** (H.264) or **Smaller File Size** (HEVC), then save.

**Check:** play the exported .mov. The picture runs in silence.

- **.mov only.** Apple says "QuickTime Player doesn't export movies as MP4 videos" ([Apple](https://support.apple.com/guide/quicktime-player/export-movies-qtp20e395859/mac)). Need MP4? [Convert the MOV to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac).
- Sending it to a Windows PC? Greater Compatibility (H.264) is the safer pick. See [why iPhone videos won't play on Windows](https://yummyorange.com/blog/iphone-video-wont-play-on-windows).
- QuickTime won't offer a size bigger than the original, so pick the video's own resolution.
- No export options showing? Apple says the movie may be copy-protected.
- Apple doesn't say whether the export changes picture quality.

![A vintage 8mm home movie camera, captioned 'Me after Edit > Remove Audio' and 'Director of a silent film now'.](meme-camera-silent.jpg)

*Base photo: [“Vintage Keystone 8mm Home Movie Camera, Model K-4C, Three Lens Turret, Made In USA, Circa 1959 (32783520200)”](https://commons.wikimedia.org/wiki/File:Vintage_Keystone_8mm_Home_Movie_Camera,_Model_K-4C,_Three_Lens_Turret,_Made_In_USA,_Circa_1959_(32783520200).jpg) by Joe Haupt from USA, [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0), via Wikimedia Commons; caption added; shared under the same licence.*

## Method 2: Drag and drop with a free app (keeps MP4)

Drag the videos, press ⌘ Command, drop on Mute. That's the whole job in YummyOrange, a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Select one video or several.
2. Start dragging them.
3. Press **⌘ Command**. The Tools wheel opens under the pointer.
4. Let go on **Mute**.

**Check:** a silent copy named "[name] muted" appears beside each video, in the same format. An MP4 stays an MP4.

![A wheel of video tools open under a video being dragged on a Mac, with the pointer on Mute and Compress, Trim, Crop and Speed around it.](app-demo.gif)

- The picture is copied, not re-encoded, so it's quick and loses no quality.
- The original isn't changed.
- Subtitle tracks are left out along with the sound.
- Everything runs on your Mac. Nothing is uploaded.
- Intel Mac? Use one of the other methods.
- [Download the free app](https://yummyorange.com/#download) or [read its source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 3: iMovie (if you're already editing)

Best when the video is already in an iMovie project. iMovie is free on the App Store, but it's a 3.6 GB download and needs a recent macOS ([App Store](https://apps.apple.com/us/app/imovie/id408981434)).

You can mute the clip, or split its sound off and delete it.

**Mute the clip** ([Apple](https://support.apple.com/guide/imovie/change-audio-volume-mov3b5ded23e/mac)):

1. Select the clip in the timeline.
2. Click the **Volume** button, then click **Mute**.

**Or detach the sound** ([Apple](https://support.apple.com/guide/imovie/add-audio-from-a-video-clip-mov267936bb2/mac)):

1. Select the clip and choose **Modify > Detach Audio** (Option-Command-B).
2. The sound moves to its own clip with a green bar. Select that clip and press Delete.

**Then export:** choose **File > Share > File**, set Format, Resolution, Quality and Compress, and save ([Apple](https://support.apple.com/guide/imovie/export-a-movie-trailer-or-clip-as-a-file-move6e0cb2ad/mac)).

**Check:** play the exported file. No sound.

- Apple doesn't say how the export affects picture quality.

## Method 4: Terminal with ffmpeg (no quality loss)

ffmpeg is a free command-line tool. It doesn't come with macOS, so with [Homebrew](https://brew.sh) set up, install it once ([Homebrew formula](https://formulae.brew.sh/formula/ffmpeg)):

```bash
brew install ffmpeg
```

Then remove the audio:

```bash
ffmpeg -i in.mp4 -c copy -an out.mp4
```

**Check:** open out.mp4. Same picture, no sound.

- `-an` leaves the audio out.
- `-c copy` copies the video without re-encoding. ffmpeg's docs say that makes it "very fast and there is no quality loss", and also warn it "might not work in some cases" ([ffmpeg](https://ffmpeg.org/ffmpeg.html)).
- Match the extension to your input: for a .mov, write `out.mov`.
- Tip: type `ffmpeg -i ` (with a space), then drag the video into the Terminal window to paste its path.

## Can Photos for Mac mute a video?

Don't count on it. Apple's guide to editing videos in Photos for Mac lists no mute option. Its only sound control is Audio Mix, for iPhone videos recorded with Spatial Audio ([Apple](https://support.apple.com/guide/photos/change-a-video-phte8a1fcd79/mac)).

- Export the video from Photos first (**File > Export**).
- Then use any method above.

## Is it safe to use an online audio remover?

We'd skip them for anything private.

- Uploading hands your video to someone else's server.
- In March 2025, the FBI's Denver field office warned that "criminals use free online document converter tools to load malware onto victims' computers," and that uploaded files can be scraped for personal data ([BleepingComputer](https://www.bleepingcomputer.com/news/security/fbi-warnings-are-true-fake-file-converters-do-push-malware/), reporting the FBI warning).
- The warning named document converters. A video site that takes your upload gets the same access to your file.
- All four methods above work on your Mac, with no upload.

## Does removing the audio make the file smaller?

Barely. The picture holds almost all the data. These figures are our math from YouTube's recommended upload settings ([YouTube Help](https://support.google.com/youtube/answer/1722171)), not a measurement of your file:

<!-- UNIQUE INSIGHT: Audio share of file size computed from YouTube's recommended bitrates: 384 / (8,000 + 384) = 4.6% at 1080p SDR; 384 / (35,000 to 45,000 + 384) = about 1% at 4K; one minute at 8 Mbps = 60 MB, at 384 kbps = 2.88 MB. -->

- **1080p:** video at 8 Mbps, stereo sound at 384 kbps. Sound is about 4.6% of the total.
- **4K:** video at 35 to 45 Mbps. Sound is about 1%.
- **One minute of 1080p:** about 60 MB of picture and under 3 MB of sound.

![Bar chart of YouTube's recommended 1080p upload bitrates: video 8 Mbps, stereo audio 0.384 Mbps, about 4.6% of the total.](audio-share-1080p.svg)

*Source: [YouTube Help, recommended upload encoding settings](https://support.google.com/youtube/answer/1722171). Our math, not a measurement of your file.*

Need a smaller file? [Compress the video](https://yummyorange.com/blog/compress-video-for-email-on-mac) instead.

## FAQ

### Does removing the audio lower the video quality?

Not with a stream copy. ffmpeg's `-c copy` and the drag-and-drop app copy the picture as it is. QuickTime and iMovie export a new file, and Apple doesn't document what that does to quality.

### Can I mute just one part of a video?

QuickTime's Remove Audio, ffmpeg's `-an` and the app's Mute all drop every second of sound. To hide a few words, [bleep them out](https://yummyorange.com/blog/bleep-out-words-in-video-on-mac). To lose a whole section, [trim it out](https://yummyorange.com/blog/trim-video-on-mac).

### How do I keep only the audio instead?

In QuickTime, choose **File > Export As > Audio Only** for an AAC file ([Apple](https://support.apple.com/guide/quicktime-player/export-movies-qtp20e395859/mac)). For MP3, see [convert a video to MP3 on a Mac](https://yummyorange.com/blog/video-to-mp3-on-mac).

### Can I mute a video that's already on YouTube?

If it has a copyright claim, yes. YouTube Studio's Erase song can mute "just the song or all audio" on a claimed video, which is an official way to deal with a Content ID claim ([YouTube Help](https://support.google.com/youtube/answer/6013276)). For other videos, mute your copy on the Mac and upload it again.

## More video fixes

- [Blur part of a video on a Mac](https://yummyorange.com/blog/blur-part-of-video-on-mac)
- [Crop a video on a Mac](https://yummyorange.com/blog/crop-video-on-mac)
- [Speed up a video on a Mac](https://yummyorange.com/blog/speed-up-video-on-mac)

*Steps checked against Apple's QuickTime Player, iMovie and Photos guides, the ffmpeg documentation and YouTube Help in December 2026.*

*Cover photo: [“Filmklappe (13989560635)”](https://commons.wikimedia.org/wiki/File:Filmklappe_(13989560635).jpg) by Tim Reckmann from Hamm, Deutschland, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
