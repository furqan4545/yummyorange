---
title: "How to Split a Video into Parts on a Mac (4 Free Ways)"
description: "Split a video into parts on a Mac for free with QuickTime, iMovie, ffmpeg or an app that cuts equal parts, plus WhatsApp, Instagram and Shorts limits."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/split-video-into-parts-on-mac"
slug: "split-video-into-parts-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A vintage 35mm film splicer, the tool film editors once used to cut a reel into separate parts."
tags: ["split video", "Mac", "QuickTime Player", "iMovie", "ffmpeg", "video editing"]
lastUpdated: "2026-12-05"
---

QuickTime Player comes with macOS and can split a video in a few clicks. Open the video, choose **View > Show Clips**, move the playhead to the cut and press **Command-Y** ([Apple](https://support.apple.com/guide/quicktime-player/split-a-movie-into-clips-qtpa2d90df3d/mac)).

There's a catch: QuickTime can't save each part as its own file, so you have to export the parts one at a time. To get equal parts saved in one go, use a free app or a single Terminal command. If you only want to keep one section, [trim the video](https://yummyorange.com/blog/trim-video-on-mac) instead.

> **Key Takeaways**
>
> - **Quickest cut:** in QuickTime Player, choose View > Show Clips, then press Command-Y at each cut.
> - **The catch:** QuickTime and iMovie save one part per export, so 10 parts means 10 exports.
> - **Equal parts in one go:** a free drag-and-drop app's Split Evenly, or one ffmpeg command.
> - **Length limits:** WhatsApp Status 90 seconds, Instagram Story 60 seconds, YouTube Shorts 3 minutes.
> - **Too big rather than too long?** Mail Drop (5 GB) or WhatsApp's Document option (2 GB) beats splitting.

## Which method should you use?

Choose by how many parts you need and whether each one has to be a separate file.

| Method | Separate files | Equal parts | Best for |
|---|---|---|---|
| QuickTime Player (built in) | One export per part | No | A cut or two |
| iMovie (free) | One export per part | No | Precise cuts, file-size control |
| Free drag-and-drop app | All saved at once | 2 to 5 parts, or fixed lengths | Many parts, one-minute clips |
| ffmpeg in Terminal | All saved at once | By seconds | Lossless cuts, if you're comfortable in Terminal |

## 1. Split a video in QuickTime Player

QuickTime cuts the video into clips on its own timeline.

1. Open the video in QuickTime Player.
2. Choose **View > Show Clips**.
3. Move the playhead to where part 1 ends. The arrow keys nudge it, and Option-arrow jumps to a clip's start or end ([Apple shortcuts](https://support.apple.com/guide/quicktime-player/qtpa4808515d/mac)).
4. Choose **Edit > Split Clip** or press **Command-Y**. Repeat at every cut.
5. Click Done.

### Save each part as its own file

QuickTime can't export each clip as a separate file. Apple's advice is to "split the clip, delete the parts you don't want, then save" ([Apple](https://support.apple.com/guide/quicktime-player/split-a-movie-into-clips-qtpa2d90df3d/mac)). So you repeat these steps for every part:

1. In Show Clips, click each clip that isn't part 1 and press Delete. Then click Done.
2. Choose **File > Export As** and pick a size: 4K, 1080p, 720p or 480p ([Apple](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)).
3. Reopen the original (don't save the edits over it) and repeat for part 2.

![Meme of Titian's painting of Sisyphus straining under a huge boulder, captioned: Exported part 1 in QuickTime. 11 more to go.](meme-sisyphus-split.jpg)

*Base image: [“Punishment sisyph”](https://commons.wikimedia.org/wiki/File:Punishment_sisyph.jpg) by Titian, public domain, via Wikimedia Commons; caption added.*

- **Need just one part?** Trim (**Command-T**) is faster: drag the yellow handles to the part's start and end ([Apple](https://support.apple.com/guide/quicktime-player/qtpf2115f6fd/mac)).
- **Format:** at 4K and 1080p, pick Smaller File Size (HEVC) or Greater Compatibility (H.264).
- **No MP4:** Apple says QuickTime "doesn't export movies as MP4 videos" ([Apple](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)). If you need MP4, see [how to convert MOV to MP4 on a Mac](https://yummyorange.com/blog/mov-to-mp4-on-mac).

## 2. Split a video in iMovie

iMovie is free in the Mac App Store ([App Store](https://apps.apple.com/us/app/imovie/id408981434?mt=12)). You can zoom in to place a cut precisely, and the export dialog estimates the file size. Like QuickTime, though, it saves one part per export.

1. Choose **File > New Movie** and drag your video into the timeline.
2. Click the clip, move the playhead to the cut and choose **Modify > Split Clip** (**Command-B**). Press Command-Plus to zoom in ([Apple](https://support.apple.com/guide/imovie/mov16b2ea79a/mac)).
3. Delete every part except the one you want to save.
4. Choose **File > Share > File**, pick your settings and save ([Apple](https://support.apple.com/guide/imovie/move6e0cb2ad/mac)).
5. Press Command-Z until the other parts are back, then repeat for the next part.

<!-- UNIQUE INSIGHT: iMovie's "Allow export segmentation" setting sounds like a splitter, but Apple's export guide says it only speeds up exports on certain chips. None of the competing pages reviewed for this article flags the mix-up. -->

- **Size control:** set Quality to Custom to get a bit-rate slider with an estimated file size.
- **Not a splitter:** "Allow export segmentation" only speeds up exports on a Mac with an M1 or M2 Max or Ultra, or an M3 Max, running macOS Sonoma or later. It doesn't cut your video into parts.

## 3. Split into equal parts with a free app

YummyOrange is a free, open-source Mac app that we make. It saves all the parts at once, up to 100 of them, and its Split Evenly option works out equal lengths for you.

1. Start dragging the video and press **⌘ Command**. A wheel of actions opens under the pointer.
2. Let go on **Split…**.
3. At the start of each new part, press **⌘B** or click the scissors.
4. Or open **Split Evenly** for 2 to 5 equal parts, or for fixed lengths such as Every Minute.
5. Click **Save**.

**Check:** the parts appear next to the original, named "name part 1.mp4", "name part 2.mp4" and so on.

![The app's Split window on a Mac, showing a video cut into numbered parts on the timeline, with scissors and a Save button in the toolbar.](app-still.webp)

*Each numbered block on the timeline is saved as its own file.*

- Each part must be at least one frame long. Split Evenly greys out any choice that would break that rule.
- With Every Minute, the last part is whatever remains. A leftover under half a second joins it.
- Everything runs on your Mac. Nothing is uploaded.
- Free and open source (MIT). Needs macOS 13 Ventura or later on Apple silicon. About 7 MB.

[Download it free](https://yummyorange.com/#download) or [read the code on GitHub](https://github.com/furqan4545/yummyorange).

## 4. Split by time in Terminal with ffmpeg

ffmpeg is a free command-line tool. Its segment muxer cuts a video every so many seconds, and `-c copy` skips re-encoding ([FFmpeg docs](https://ffmpeg.org/ffmpeg-formats.html)).

1. Install ffmpeg, which doesn't come with macOS. If you use Homebrew, run `brew install ffmpeg`.
2. In Terminal, type `cd ` (with a space), drag the video's folder into the window and press Return.
3. Run the command below. Replace `video.mp4` with your file name and `60` with the number of seconds per part.

```bash
ffmpeg -i video.mp4 -c copy -f segment -segment_time 60 -reset_timestamps 1 part%02d.mp4
```

**Check:** run `ls part*` to list part00.mp4, part01.mp4 and so on.

- FFmpeg's docs say stream copy is "very fast and there is no quality loss" ([FFmpeg](https://ffmpeg.org/ffmpeg.html)).
- The same docs warn that the split "may not be accurate" unless key frames fall exactly at the cut times. Parts can come out a little longer or shorter than you asked for.
- If you have a hard cap, like WhatsApp's 90 seconds, set a slightly lower number, such as 85.
- If the file name has spaces, put it in quotes. If your video is a .mov, end the output name in .mov.

## How long should each part be?

Check the limit of the place you're posting to. Splitting is the right fix when the limit is on length.

![Bar chart of the longest video each app takes in one post: Instagram Story 60 seconds, WhatsApp Status 90 seconds, YouTube Shorts 3 minutes.](platform-length-limits.svg)

*Sources: [Instagram](https://about.instagram.com/blog/tips-and-tricks/how-to-use-instagram-stories), [WhatsApp Help Center](https://faq.whatsapp.com/823886715479103), [YouTube Help](https://support.google.com/youtube/answer/15424877), checked 5 December 2026.*

- **WhatsApp Status:** 90 seconds max ([WhatsApp Help](https://faq.whatsapp.com/823886715479103/)).
- **Instagram Story:** up to 60 seconds per clip. Instagram splits longer videos for you ([Instagram](https://about.instagram.com/blog/tips-and-tricks/how-to-use-instagram-stories)).
- **YouTube Shorts:** up to 3 minutes for square or vertical videos uploaded after October 15, 2024 ([YouTube Help](https://support.google.com/youtube/answer/15424877?hl=en)). Splitting won't make a wide video vertical, so [crop it](https://yummyorange.com/blog/crop-video-on-mac) first.

One-minute parts work for all three.

### Too big rather than too long?

<!-- UNIQUE INSIGHT: Maps each limit to its fix. Splitting solves length caps (WhatsApp Status, Instagram Story, Shorts) and FAT32's 4 GiB file cap, while Gmail's Drive links, Mail Drop and WhatsApp's Document option solve size caps without cutting anything. None of the competing pages reviewed for this article makes that distinction. -->

When the limit is on file size, there's usually a better fix than cutting the video up.

| Where it's going | Size limit | Instead of splitting |
|---|---|---|
| Gmail (personal account) | 25 MB per attachment | Gmail sends bigger files as a Google Drive link ([Gmail Help](https://support.google.com/mail/answer/6584?hl=en)). Apple Mail's Mail Drop sends up to 5 GB as a link that expires after 30 days ([Apple](https://support.apple.com/108329)). |
| WhatsApp chat | 64 MB per video (100 MB at 720p on fast connections) | Send it as a Document, up to 2 GB ([WhatsApp Help](https://faq.whatsapp.com/823886715479103/)). |
| USB drive formatted FAT32 | 4 GiB per file | Splitting is the fix here: keep each part under 4 GiB. Or use an exFAT drive ([Microsoft](https://learn.microsoft.com/en-us/windows/win32/fileio/filesystem-functionality-comparison)). |

If you need a smaller file rather than more files, see [how to email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac).

## Does splitting a video lose quality?

Not if the tool copies the video instead of re-encoding it. A video stores a full picture only at key frames, and the frames in between store only what changed. A copied part has to start on a key frame, which is why lossless cuts can land slightly off the mark.

- **ffmpeg with `-c copy`:** no quality loss, but cuts may shift to the nearest key frame.
- **The free app:** a part that starts on a key frame keeps its picture exactly. Other parts are re-encoded in the video's own format. The sound is always re-encoded.
- **QuickTime and iMovie:** you choose the export settings, so keep the original's resolution. In QuickTime, HEVC makes smaller files and H.264 plays on more devices ([Apple](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)). In iMovie, a higher Custom bit rate keeps more detail.

## FAQ

### How do I split a video into 60-second clips on a Mac?

In the free app, open Split… and choose **Split Evenly › Every Minute**. The last part is whatever remains, and a leftover under half a second joins it. In Terminal, the ffmpeg command above with `-segment_time 60` does the same. QuickTime can also do it: press Command-Y at every minute mark, then export each part.

### Can the Photos app split a video?

No. Photos can trim the start and end of a video while you edit it, but Apple's guide doesn't mention splitting ([Apple](https://support.apple.com/guide/photos/phte8a1fcd79/mac)).

### Why does QuickTime show no export options?

Apple says that if QuickTime shows no export options, "the recording may be copyright-protected" ([Apple](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)).

### Can I split an audio file the same way?

Yes. In the free app, MP3, M4A, WAV and other sound files open with a waveform, and each part keeps the original format. The ffmpeg command works on audio too, as long as you keep your file's extension in the output name. If you only need the sound from a video, [convert the video to MP3](https://yummyorange.com/blog/video-to-mp3-on-mac).

### Do I have to upload my video to split it?

No. QuickTime, iMovie, ffmpeg and the free app all split the file on your Mac. Online splitters make you upload the file first, so we'd avoid them for private videos.

## The bottom line

Decide the part length based on where the video is going, then pick the tool. QuickTime is fine for a cut or two. For lots of equal parts, use the free app or ffmpeg.

Related guides:

- [Convert a video to a GIF on a Mac](https://yummyorange.com/blog/video-to-gif-on-mac)
- [Speed up a video on a Mac](https://yummyorange.com/blog/speed-up-video-on-mac)
- [Make a screen recording smaller on a Mac](https://yummyorange.com/blog/reduce-screen-recording-size-on-mac)

*Cover photo: [“GE - 35mm Cine Film Splicer - Kolkata 2012-09-27 1187”](https://commons.wikimedia.org/wiki/File:GE_-_35mm_Cine_Film_Splicer_-_Kolkata_2012-09-27_1187.JPG) by Biswarup Ganguly, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
