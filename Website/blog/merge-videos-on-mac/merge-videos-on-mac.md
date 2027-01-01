---
title: "How to Merge Videos on a Mac: Combine Clips for Free"
description: "Merge videos on a Mac for free with QuickTime's Add Clip to End, iMovie, Terminal or one drag in a free app. Plus clip order, black bars and quality."
date: "2026-12-07"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/merge-videos-on-mac"
slug: "merge-videos-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A Steenbeck 16 mm flatbed film editing table with its reel plates, two speakers, a desk lamp and a splicer, the machine editors once used to join film into one reel."
tags: ["merge videos", "combine videos", "Mac", "QuickTime Player", "iMovie", "ffmpeg"]
lastUpdated: "2026-12-07"
---

To merge videos on a Mac, open the first clip in QuickTime Player and choose **View > Show Clips**. With nothing selected, choose **Edit > Add Clip to End**, pick the next clip and click **Choose media** ([Apple](https://support.apple.com/guide/quicktime-player/qtp00386594f/mac)). Repeat for each clip, click **Done**, then save with **File > Export As**. QuickTime comes with macOS, so there's nothing to install or upload.

These steps are for macOS Golden Gate (27), the newest version in Apple's QuickTime guide. Want the opposite? See [how to split a video into parts](https://yummyorange.com/blog/split-video-into-parts-on-mac).

> **Key Takeaways**
>
> - **Built in:** QuickTime's Edit > Add Clip to End joins clips. It saves a .mov file, not an MP4.
> - **More control:** iMovie is free. Drag clips into the timeline, reorder them, add transitions, then export as MP4.
> - **One drag:** a free drag-and-drop app merges two or more clips in one go. Clips with the same size, frame rate and settings are joined without re-encoding the picture.
> - **Clip order:** number your clips (01, 02, 03) before you merge. Some tools can't reorder afterwards.
> - **Mixed shapes:** the free app fits a vertical phone clip into a wide video with black bars. iMovie crops 4:3 clips to fill a 16:9 movie.

## Which way should you merge videos?

All four ways are free and run on your Mac. Pick by what you need.

| Method | Best for | Clip order | Clips of different shapes | Saves as |
|---|---|---|---|---|
| QuickTime Player (built in) | A few clips, fast | Add in order, drag to fix | Apple's guide doesn't say | .mov |
| iMovie (free) | Titles, transitions, music | Drag in the timeline | 4:3 is cropped to fill 16:9 | MP4 or MOV |
| Free drag-and-drop app | Many clips, no editing | The drag's order: name clips first | Fitted with black bars | The first clip's format |
| ffmpeg in Terminal | Lossless joins of matching clips | The list's order | Not with `-c copy` | Any |

## Method 1: Combine videos in QuickTime Player

QuickTime adds whole movies to the one you have open ([Apple](https://support.apple.com/guide/quicktime-player/qtp00386594f/mac)).

1. Open the first clip in QuickTime Player.
2. Choose **View > Show Clips**. A strip of clips appears.
3. With nothing selected, choose **Edit > Add Clip to End**.
4. Pick the next clip and click **Choose media**. Repeat for every clip.
5. Click **Done**.
6. Choose **File > Export As** and pick 4K, 1080p, 720p or 480p ([Apple](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)).

**Check:** play the exported file through every join.

- **Add to the start:** hold Option and choose **Edit > Add Clip to Beginning**.
- **Add to the middle:** select a clip in the strip, then choose **Edit > Insert Clip After Selection**.
- **Wrong order?** Drag clips in the strip before you click Done.
- **No MP4:** Apple says QuickTime "doesn't export movies as MP4 videos." Need one? [Convert the MOV to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac).
- **Smaller file:** at 4K and 1080p, choose Smaller File Size (HEVC). Greater Compatibility (H.264) plays on more devices.

## Method 2: Merge clips in iMovie

iMovie is free in the Mac App Store. Version 10.4.6 needs macOS 26.6 or later and takes 3.6 GB ([App Store](https://apps.apple.com/us/app/imovie/id408981434?mt=12)). It's the pick when you want transitions or titles between clips.

1. Choose **File > New Movie**.
2. Click **Import** in the toolbar and import your clips. Or select them in Finder and drag them onto an event in iMovie's Libraries list ([Apple](https://support.apple.com/guide/imovie/import-media-from-your-mac-mov6fa10197d/mac)).
3. Drag each clip from the browser to the timeline, or select it and choose **Edit > Add to Movie** ([Apple](https://support.apple.com/guide/imovie/mov42b64e075/mac)).
4. To reorder, drag a clip left or right in the timeline ([Apple](https://support.apple.com/102353)).
5. Click **Share**, then **File**. Pick a resolution, then save ([Apple](https://support.apple.com/102371)).

**Check:** scrub through each join in the exported file.

- **Shapes:** Apple says that if you add 4:3 video to a 16:9 project, iMovie "automatically crops the video to fit the full 16:9 frame." Check the edges of any clip with a different shape.
- **MP4:** Apple says you "can export your iMovie video as an MP4."
- **Want more than joining?** Compare iMovie with the other [free video editors for Mac](https://yummyorange.com/blog/best-free-video-editor-for-mac).

## Method 3: Merge videos in one drag with a free app

Drag the clips, press ⌘ Command and let go on **Merge**. That's how it works in YummyOrange, a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac, takes about 7 MB and runs entirely on your Mac. It uploads nothing and needs no account.

1. **Rename or sort the clips in order first**, for example "01 Arrival", "02 Beach", "03 Sunset". Merge joins them in the order the drag hands them over and can't reorder them.
2. Select the clips in Finder.
3. Start dragging them, then press **⌘ Command**. A wheel of actions opens under the pointer.
4. Let go on **Merge**. It only shows when you drag two or more videos, and it runs at once, with its progress on screen.

**Check:** "*first clip's name* merged.mp4" (or .mov for MOV clips) appears next to the first clip. Play it through. Your clips don't change.

![The Clothesline hanging under a Mac's menu bar with one card pinned to its string: a thumbnail of a lake at sunset with a 0:11 play badge, named 1 Lake merged.mp4.](app-still.webp)

*Three clips merged into one file, hung on the Clothesline, where new files show up by default.*

- **Matching clips stay lossless.** When every clip is H.264 or HEVC with the same size, frame rate and settings, the picture is copied as is. The sound is re-encoded once, so it stays in sync at each join.
- **Clips that don't match** (a different size, frame rate or format) are re-encoded as H.264 and fitted to the first clip's size and frame rate. Nothing is stretched: a clip of another shape gets black bars.
- **Format:** it keeps the first clip's MP4, MOV, M4V or MKV. Anything else, such as AVI, becomes an MP4.
- **First use:** if your Mac has no ffmpeg, the app downloads its free ffmpeg helper (about 11 MB) once, soon after launch or when you first merge. The merge runs as soon as it's there.
- **Videos with videos only.** It won't mix a video with a sound file. Two or more sound files, such as voice memos, merge into one sound file.
- **Never overwrites:** merge again and you get "*name* merged 2.mp4".
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 4: Join clips in Terminal with ffmpeg

ffmpeg is a free command-line tool. Its concat demuxer joins clips without re-encoding, but FFmpeg's docs say "All files must have the same streams (same codecs, same time base, etc.)" ([FFmpeg](https://ffmpeg.org/ffmpeg-formats.html)).

1. Install ffmpeg. It doesn't come with macOS. With Homebrew, run `brew install ffmpeg`.
2. Put the clips in one folder and name them 01, 02, 03 so they sort in order.
3. In Terminal, type `cd ` (with a space), drag the folder into the window and press Return.
4. Run these two lines:

```bash
printf "file '%s'\n" *.mp4 > list.txt
ffmpeg -f concat -safe 0 -i list.txt -c copy merged.mp4
```

**Check:** open list.txt to see the order, then play merged.mp4.

- **Use 01, not 1.** Terminal sorts names letter by letter, so "10" comes before "2".
- **Running it again?** Delete merged.mp4 first, or the old result joins the list.
- **MOV clips:** change both `.mp4` to `.mov`.
- **Names with an apostrophe** break the list. Rename those clips.

## Online video mergers: free limits

Adobe Express and Kapwing merge videos in a browser, but you upload your clips first. Here's what their own pages said on December 7, 2026:

| Site | Free plan | Watermark |
|---|---|---|
| Adobe Express | Files up to 1 GB, each clip up to 1 hour | Its merge page doesn't say |
| Kapwing | 2 GB uploads, exports up to 4 minutes at 720p | Yes, on free exports |

*Sources: [Adobe Express merge video](https://www.adobe.com/express/feature/video/merge), [Kapwing pricing](https://www.kapwing.com/pricing).*

Private clips? Methods 1 to 4 run on your Mac and upload nothing.

## Does merging videos lose quality?

Only when the video is re-encoded. A lossless join copies the compressed picture as is. A re-encode compresses every frame again, which loses a little detail and takes longer. ffmpeg's `-c copy` and the free app join matching clips losslessly. In QuickTime and iMovie, export at the original's resolution.

![The Laughing Cavalier by Frans Hals, a smug man in a wide black hat and lace collar, captioned 'Same camera, same settings, merged' above and 'Not one frame re-encoded' below.](meme-cavalier-lossless.jpg)

*Base image: [“The Laughing Cavalier”](https://commons.wikimedia.org/wiki/File:Cavalier_soldier_Hals-1624x.jpg) by Frans Hals, 1624, public domain, via Wikimedia Commons; caption added.*

<!-- UNIQUE INSIGHT: Measured on this page's own sample clips (7 Dec 2026): ffmpeg's -c copy join of two AAC clips came out 53 ms longer in sound than in picture (95 ms over two joins), while the app's merge came out exact (product-facts.md, runs F and G). -->

### Watch the sound at each join

We joined two short clips made for this page (4 s and 3.5 s, AAC sound) with the ffmpeg command above. The picture came out exactly 7.5 s, but the sound ran 53 ms longer. Three clips added 95 ms, so each join pushes the next clip's sound a little behind its picture. The free app's merge of the same clips came out exact. It re-encodes the sound once for this reason.

- **A few joins:** about 50 ms each.
- **Many joins of people talking:** it adds up, so check the lips near the end, or use the free app.

## Something went wrong?

- **Clips in the wrong order:** in QuickTime or iMovie, drag them into place. With the free app, delete the merged file, number the clip names and merge again.
- **Black bars:** your clips have different shapes. In the free app, the result takes the first clip's shape, so put a clip of the shape you want first, or [crop the clips](https://yummyorange.com/blog/crop-video-on-mac) to one shape before you merge.
- **Merge isn't on the wheel:** drag two or more files, all videos or all sounds. A video plus an MP3 isn't offered.
- **"Read-only" message:** the app saves next to the first clip. Move the clips to a folder you can write to, such as Movies.
- **Need MP4, got MOV:** QuickTime only exports .mov. Export from iMovie as MP4, or [convert MOV to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac).
- **Too big to send:** [shrink the video for email](https://yummyorange.com/blog/compress-video-for-email-on-mac).
- **Extra footage at the start or end:** [trim the video](https://yummyorange.com/blog/trim-video-on-mac) before or after merging.

## FAQ

### How do I merge two videos on a Mac?

Open the first in QuickTime Player, choose **View > Show Clips**, then **Edit > Add Clip to End** and pick the second. Click **Done** and choose **File > Export As**. The steps are the same on a MacBook Air, a MacBook Pro or a desktop Mac.

### Can I combine videos on a Mac without iMovie?

Yes. QuickTime Player comes with macOS and joins clips with Add Clip to End. ffmpeg and the free drag-and-drop app do it too.

### Why does my merged video have black bars?

The clips have different shapes, such as a vertical phone clip and a wide camera clip. The free app fits every clip into the first clip's frame without stretching, so the gaps are black. Apple says iMovie crops 4:3 clips to fill a 16:9 movie instead.

### How do I merge videos without a watermark?

QuickTime, iMovie, ffmpeg and the free app add no watermark. Kapwing's free plan does.

## Next steps

- [Split a video into parts](https://yummyorange.com/blog/split-video-into-parts-on-mac), the opposite job.
- [Trim a video](https://yummyorange.com/blog/trim-video-on-mac) to cut the start or end.
- [Trim an audio file](https://yummyorange.com/blog/trim-audio-on-mac) before you join voice memos.

*Steps follow Apple's QuickTime Player guide for macOS Golden Gate (27) and its iMovie guide for iMovie 10.4.6, as of December 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude), and every YummyOrange claim was checked against the app's own code before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
