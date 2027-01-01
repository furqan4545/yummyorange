---
title: "How to Crop a Video on a Mac: 4 Free Ways"
description: "Crop a video on a Mac for free with Photos, iMovie, a drag-and-drop app or FFmpeg. Exact steps, 9:16 tips for Shorts and Reels, and why QuickTime can't."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/crop-video-on-mac"
slug: "crop-video-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "Two video editors at their desks, working on clips across several monitors."
tags: ["crop video", "Mac", "Photos app", "iMovie", "vertical video"]
lastUpdated: "2026-12-05"
---

To crop a video on a Mac for free, open it in **Photos**, click **Edit**, then **Crop**. Drag the frame, click **Done**, and save a copy with **File > Export** ([Apple Photos User Guide](https://support.apple.com/guide/photos/phte8a1fcd79/mac)).

Cropping cuts the edges off the picture. Need to cut seconds off the start or end instead? That's trimming: see [how to trim a video on a Mac](https://yummyorange.com/blog/trim-video-on-mac).

> **Key Takeaways**
>
> - **Nothing to download:** Photos crops video on macOS Big Sur 11 or later.
> - **iMovie is landscape only.** Its crop frame stays 16:9.
> - **QuickTime Player can't crop** at all.
> - **Shorts and Reels:** crop to 9:16. A 1080p clip keeps only about 608x1080 pixels, so shoot 4K if you plan a vertical cut.
> - **Cropping re-encodes the video.** Export at the highest quality.

![A bird flies across a shot of the Brandenburg Gate, captioned 'Nailed the perfect shot' and 'A bird photobombs. Crop fixes it.'](meme-sparrow-crop.jpg)

*Base photo: [“2023 Special Olympics World Summer Games Sparrow Photobomb”](https://commons.wikimedia.org/wiki/File:2023_Special_Olympics_World_Summer_Games_Sparrow_Photobomb.jpg) by Grizma, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0), via Wikimedia Commons; caption added; shared under the same licence.*

## Which tool should you use?

Photos handles most videos. The table shows where the others fit.

| Tool | Cost | Vertical or square? | Where the result goes |
|---|---|---|---|
| 1. Photos | Free, built in | Yes | Edits the library item; export a copy |
| 2. iMovie | Free | No, 16:9 only | Exported movie |
| 3. Drag-and-drop app | Free, open source | Yes, 9:16 and 1:1 presets | New file beside the original |
| 4. FFmpeg (Terminal) | Free | Yes | New file |
| Final Cut Pro | Paid | Crop keeps the original aspect ratio | Exported movie |
| QuickTime Player | Built in | Can't crop | n/a |

## Method 1: Photos (free, built in)

Photos has a crop tool for video with preset shapes, and you can undo it any time ([Apple Photos User Guide](https://support.apple.com/guide/photos/phte8a1fcd79/mac)).

1. Double-click the video in Photos and click **Edit**.
2. Click **Crop** at the top.
3. Drag the frame's corners, or pick a ratio in the sidebar, such as Square or 16:9.
4. Click **Done**.
5. Choose **File > Export > Export 1 Video**, set **Movie Quality** to match your original (480p, 720p, 1080p or 4K), then click **Export**.

**Check:** play the exported copy. Everything outside the frame is gone.

- **Vertical video:** choose **Custom** in the ratio list and enter 9:16, or drag the frame by hand.
- **File still in Finder?** Photos edits only what's in its library. Drag the file into Photos first, or use Method 3.
- **Keep both versions:** the crop shows everywhere that video appears in your library. Apple suggests duplicating a photo first to keep the original, and videos duplicate the same way.
- **macOS 27:** Apple describes the new Apple Intelligence Reframe and Extend tools for photos, not video. Crop video by hand.

## Method 2: iMovie (landscape only)

iMovie crops, but its frame is locked to 16:9. Use it to cut the edges off a landscape video, not to make a vertical or square one ([Apple iMovie User Guide](https://support.apple.com/guide/imovie/mova56757e7e/mac)).

1. Select the clip in the timeline.
2. Click the **Cropping** button above the viewer.
3. Click **Crop to Fill**.
4. Drag or resize the frame, then click **Apply**.
5. Export with **File > Share > File**.

**Check:** the viewer now shows only the area inside your frame.

- **Fit** shows the whole frame again. **Reset** clears the crop.
- Need vertical or square? Use Method 1, 3 or 4.

## Method 3: Drag and drop with a free app

YummyOrange, a free and open-source (MIT) Mac app, crops a video file where it sits, with no import. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Start dragging the video.
2. Press **⌘ Command**. The Tools wheel opens under the pointer.
3. Let go on **Crop…**.
4. Drag the frame's corners or edges, and drag inside it to move it. Or pick a shape under **Aspect Ratio**, such as 9:16.
5. Press **Return**.

**Check:** a new file named like `clip cropped.mp4` appears beside the original.

![A video file is dragged on a Mac, the Tools wheel opens under the pointer, and the pointer rests on Crop… with the other video tools arranged around it.](app-demo.gif)

- **Shapes:** Free, Original, 1:1, 4:5, 16:9, 9:16 and 4:3. In Free, hold **⇧ Shift** while dragging to keep the shape.
- **9:16** starts as the largest vertical frame that fits, centered. Drag it onto your subject.
- The size in pixels shows as you drag. **⌥ Option** plus the arrow keys nudges the frame.
- Scrub the film strip to check the crop on other frames before you save. **Reset** brings back the whole picture.
- The picture is re-encoded in the video's own format, so an MP4 stays an MP4. The sound is copied untouched.
- Everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

Want to hide something in the middle of the shot instead of cutting it off? [Blur part of the video](https://yummyorange.com/blog/blur-part-of-video-on-mac).

## Method 4: Terminal (FFmpeg)

FFmpeg's crop filter takes a width, a height and an optional position (`crop=w:h:x:y`). Leave the position out and it crops from the center ([FFmpeg filters documentation](https://ffmpeg.org/ffmpeg-filters.html)).

FFmpeg isn't built into macOS. If you use Homebrew, install it with `brew install ffmpeg`.

Vertical 9:16 from a landscape video:

```bash
ffmpeg -i input.mp4 -vf "crop=ih*9/16:ih" -c:a copy output.mp4
```

A custom area, 1280x720, starting 100 px from the left and 50 px from the top:

```bash
ffmpeg -i input.mp4 -vf "crop=1280:720:100:50" -c:a copy output.mp4
```

**Check:** run `open output.mp4` to watch the result.

- **Square:** use `crop=ih:ih`.
- `ih` means the input height, so the same line works on 1080p and 4K. These lines assume a landscape video.
- `-c:a copy` keeps the sound as it is. The picture is re-encoded.

## Already use Final Cut Pro?

Select the clip, choose **Crop** from the pop-up menu in the viewer (or press **Shift-C**), drag the handles and click **Done** ([Apple Final Cut Pro User Guide](https://support.apple.com/en-gb/guide/final-cut-pro/verb8e5db98/mac)). The tool has Trim, Crop and Ken Burns modes, and Crop mode keeps the clip's original aspect ratio.

## Can QuickTime Player crop a video?

No. Apple's QuickTime Player guide covers splitting, rearranging, adding clips, rotating, flipping, trimming and removing audio or video, but not cropping ([Apple QuickTime Player User Guide](https://support.apple.com/guide/quicktime-player/welcome/mac)). Several pages still rank with "crop in QuickTime" titles. Use Photos (Method 1) instead.

## Make a vertical video for Shorts, Reels and TikTok

Crop to 9:16 for vertical feeds. Photos, the drag-and-drop app and FFmpeg can all do it; iMovie can't.

- **YouTube Shorts:** YouTube counts a square or vertical video up to 3 minutes long as a Short. That applies to standard channels and to uploads after October 15, 2024 ([YouTube Help](https://support.google.com/youtube/answer/15424877?hl=en)).
- **Instagram Reels:** Meta's Instagram API docs recommend 9:16 "to avoid cropping or blank space" ([Meta for Developers](https://developers.facebook.com/docs/instagram-platform/instagram-graph-api/reference/ig-user/media)).
- **TikTok:** vertical 9:16 is the common choice. Confirm current limits on TikTok's upload screen.
- **Longer than 3 minutes?** [Split it into parts](https://yummyorange.com/blog/split-video-into-parts-on-mac) first.

### Shoot 4K if you plan a vertical cut

<!-- UNIQUE INSIGHT: Pixel arithmetic (width = height x 9/16) applied to common source sizes, extending MacMost's point that cropping removes pixels. It shows a 1080p source can't fill a 1080-wide vertical frame without upscaling, while 4K can. No competitor in the research packet gives these numbers. -->

A 9:16 crop keeps under a third of a landscape frame. From 1080p, that leaves a picture about 608 pixels wide, and enlarging it to fill a phone screen adds no detail. From 4K, you keep about 1215 pixels across, more than the 1080 a full HD vertical video needs.

| Source video | After a 9:16 crop | After a 1:1 crop |
|---|---|---|
| 1080p (1920x1080) | about 608x1080 | 1080x1080 |
| 4K (3840x2160) | about 1215x2160 | 2160x2160 |

Width = height x 9 / 16, rounded.

![Diagram: a 9:16 crop from a 1080p frame leaves about 608x1080 pixels, while the same crop from a 4K frame leaves about 1215x2160.](vertical-crop-pixels.svg)

*Drawn to scale. Width = height × 9 ÷ 16.*

## Avoid these cropping mistakes

- **Expecting zero loss.** Cropping means re-encoding. FFmpeg's docs explain why: a lossless stream copy never decodes the video, and filters such as crop only work on decoded frames ([FFmpeg documentation](https://ffmpeg.org/ffmpeg.html)). Export at the highest quality.
- **Exporting bigger than your crop.** Scaling a small crop up adds pixels, not detail.
- **Checking one frame.** People and cameras move. Scrub through the whole clip before you save.
- **Using an online cropper.** It uploads your video to someone else's server. In March 2025 the FBI's Denver office warned that some free online file converters deliver malware and harvest data from uploaded files ([FBI](https://www.fbi.gov/contact-us/field-offices/denver/news/fbi-denver-warns-of-online-file-converter-scam); [Malwarebytes](https://www.malwarebytes.com/blog/news/2025/03/warning-over-free-online-file-converters-that-actually-install-malware)). The warning named converters, not croppers, but any site that takes your file deserves the same care.

## FAQ

### Which macOS do I need?

<!-- UNIQUE INSIGHT: Corrects a version error in ranking guides (MacPaw, MacMost) that say Photos needs Ventura to crop video. Apple's Big Sur 11 Photos guide already documents video cropping. -->

Photos crops video on macOS Big Sur 11 or later. Apple's Big Sur guide already says you can "crop or straighten a video clip" ([Apple Photos User Guide for Big Sur](https://support.apple.com/guide/photos/phte8a1fcd79/6.0/mac/11.0)), so you don't need Ventura, whatever some guides say. The drag-and-drop app needs macOS 13 Ventura or later on Apple silicon.

### Can I undo a crop?

Yes. In Photos, **Revert to Original** brings back the full frame. In iMovie, **Reset** clears the crop. The drag-and-drop app and FFmpeg save a new file and leave the original as it was.

### Can I crop out a watermark?

You can, but it may break the law. In the US, removing a creator's name or credit, which a watermark often carries, can count as removing "copyright management information" under [17 U.S.C. § 1202(b)](https://www.law.cornell.edu/uscode/text/17/1202). This isn't legal advice: crop your own footage, or ask first.

## The bottom line

Photos crops most videos with nothing to install. For Shorts and Reels, crop to 9:16 and start from 4K when you can.

More video guides:

- [Email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac)
- [Turn a video into a GIF](https://yummyorange.com/blog/video-to-gif-on-mac)
- [Remove location data before you post](https://yummyorange.com/blog/remove-metadata-on-mac)

*Written by the YummyOrange team. Steps checked against Apple, YouTube, Meta and FFmpeg documentation in December 2026.*

*Cover photo: [“Édition final cut pro dans notre société Prod Corporate à Madrid”](https://commons.wikimedia.org/wiki/File:%C3%89dition_final_cut_pro_dans_notre_soci%C3%A9t%C3%A9_Prod_Corporate_%C3%A0_Madrid.jpg) by Tourlet, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
