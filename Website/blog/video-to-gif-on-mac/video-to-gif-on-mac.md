---
title: "How to Convert a Video to a GIF on a Mac: 6 Free Ways"
description: "Turn a video into a GIF on a Mac for free with Shortcuts, Gifski, Keynote, Terminal or a drag-and-drop app, then shrink it to fit GitHub, X or GIPHY."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/video-to-gif-on-mac"
slug: "video-to-gif-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A zoetrope at a technical museum in Nizhny Novgorod, the spinning drum that looped picture frames long before the animated GIF."
tags: ["video to GIF", "GIF", "Mac", "Shortcuts", "screen recording"]
lastUpdated: "2026-12-05"
---

QuickTime Player and Finder can't save a GIF ([Sindre Sorhus](https://sindresorhus.com/guides/convert-video-to-gif-mac)). The built-in way is the **Make GIF** action in the Shortcuts app, which came to the Mac with macOS Monterey ([Apple](https://www.apple.com/newsroom/2021/10/macos-monterey-is-now-available/)). Free apps add size and quality settings, and ffmpeg in Terminal gives you full control.

Only want a few seconds? [Trim the video first](https://yummyorange.com/blog/trim-video-on-mac), then convert the short copy.

> **Key Takeaways**
>
> - **Built in:** Shortcuts' Make GIF action converts a video on macOS Monterey or later. It has no quality setting.
> - **Most settings, free:** Gifski sets size, frame rate, quality and looping. Its current version needs macOS 26.
> - **Fewest steps:** in a free drag-and-drop app, drag the video, press Shift and drop it on GIF.
> - **GIFs are heavy.** In one web.dev example, a 3.7 MB GIF was 551 KB as an MP4. Trim it, narrow it and lower the frame rate to shrink yours.
> - **Private clip?** Convert it on your Mac. Online converters upload the file.

## Which method should you use?

| Method | Best for | Catch |
|---|---|---|
| 1. Shortcuts | Nothing to install | No quality setting |
| 2. Gifski | Most settings in a free app | Current version needs macOS 26 |
| 3. Drag-and-drop app | Fewest steps, many videos at once | Apple silicon only; 12 fps, up to 720 px wide |
| 4. Keynote | Trim and export in one Apple app | Video on a slide is a workaround |
| 5. Terminal (ffmpeg) | Full control | Needs Homebrew and one command |
| 6. ezgif | Any computer, nothing to install | Uploads your file unless you process it in the browser |

## Method 1: Shortcuts (built in)

Shortcuts includes a **Make GIF** action ([Apple](https://support.apple.com/guide/shortcuts-mac/apdf22b0444c)) that accepts a video ([Sindre Sorhus](https://sindresorhus.com/guides/convert-video-to-gif-mac)). The quickest start is the ready-made Make GIF shortcut in the Gallery ([iDownloadBlog](https://www.idownloadblog.com/2024/07/03/how-to-convert-video-to-gif/)).

1. Open **Shortcuts** and click **Gallery**.
2. Search for **Make GIF** and add the shortcut.
3. Run it on your video.

**Check:** select the new GIF in Finder and press **Space** to play it.

- **Settings:** edit the Make GIF action to change frame timing, size and looping ([MacMost](https://macmost.com/creating-photo-collages-and-gifs-using-mac-shortcuts.html)). There's no quality setting.
- **"The input is not a video that can be edited"?** One user hit this error on [Apple's forum](https://discussions.apple.com/thread/255452995). Try Method 2 or 3.

## Method 2: Gifski (most settings)

Gifski is a free, open-source (MIT) Mac app that turns videos into GIFs ([GitHub](https://github.com/sindresorhus/Gifski)).

1. Get Gifski from the Mac App Store or GitHub.
2. Drag your video into its window.
3. Set size, frame rate, quality and looping.
4. Convert, then save the GIF.

**Check:** play the GIF in Quick Look, then look at its size in Finder.

- Up to 50 frames a second.
- The current version needs macOS 26 or later. Older versions run on older macOS.

## Method 3: Drag and drop with a free app

YummyOrange is a free, open-source (MIT) Mac app that makes a GIF in one drag. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. With the app running in the menu bar, start dragging the video.
2. Press **⇧ Shift**. The Convert wheel opens under the pointer.
3. Let go on **GIF**.

![A video is dragged on a Mac and the Convert wheel opens under the pointer, which rests on GIF, with MOV, MKV, WebM, AVI, WMV, MP3, M4A and WMA around it.](app-demo.gif)

**Check:** dropping *clip.mov* puts *clip.gif* beside it. If that name is taken, you get *clip 2.gif*.

- 12 frames a second, at most 720 pixels wide, with a color palette made for each clip.
- No sound, and it loops forever.
- Drag several videos to get one GIF each.
- Takes screen recordings, iPhone videos, MOV, MP4, MKV, WebM and more.
- Want it shorter? Drag the video, press **⌘ Command**, let go on **Trim…**, then convert the trimmed copy. **Crop…** cuts the picture down the same way.
- The video isn't changed. Everything runs on your Mac, and nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 4: Keynote

Keynote, Apple's free presentation app, exports slides as an animated GIF with your choice of resolution and frame rate ([Apple](https://support.apple.com/guide/keynote/tan30ff1f63c/mac)). To use it for video, put the clip on a slide first. That workaround comes from [MacMost](https://macmost.com/?p=30167) and [Setapp](https://setapp.com/how-to/convert-video-to-gif), not Apple.

1. Make a new presentation and drag your video onto a slide.
2. To shorten it, open the **Format** sidebar, click **Movie** and use **Trim**.
3. Choose **File > Export To > Animated GIF**.
4. Pick **Resolution** and **Frame Rate**, then save.

**Check:** play the GIF and make sure the clip moves.

## Method 5: Terminal with ffmpeg

ffmpeg gives you full control, and its palette method gets better colors than a plain conversion ([Sindre Sorhus](https://sindresorhus.com/guides/convert-video-to-gif-mac)). Install it once with [Homebrew](https://brew.sh):

```bash
brew install ffmpeg
```

Open Terminal, type `cd ` (with a space), drag the video's folder into the window and press Return. Then run this, with your file's name in place of `clip.mov`:

```bash
ffmpeg -i clip.mov -vf "fps=12,scale=720:-1:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse" clip.gif
```

**Check:** `ls -lh clip.gif` shows the file and its size.

- `fps=12` sets the frame rate. `scale=720:-1` sets the width, and the height follows.
- `palettegen` builds a palette from your clip, and `paletteuse` applies it.
- Only part of the clip: add `-ss 5 -t 3` before `-i` to take 3 seconds starting at 0:05.
- Play once instead of looping: add `-loop -1` before `clip.gif`.

## Method 6: ezgif in your browser

ezgif is a website, so there's nothing to install. It takes videos up to 200 MB ([ezgif](https://ezgif.com/video-to-gif)).

1. Open [ezgif's video to GIF page](https://ezgif.com/video-to-gif).
2. Pick your video. Turn on in-browser processing to keep it on your computer.
3. Convert, then save the GIF.

- Without in-browser processing, the file is uploaded. ezgif says "All uploaded files are automatically deleted 1 hour after upload."
- Private clip? Use a method that runs on your Mac.

## How do you turn a screen recording into a GIF?

Record a clip with the Screenshot toolbar, then convert it with any method above. Recordings save as .mov files ([Apple](https://support.apple.com/guide/mac-help/mh26782)).

1. Press **Shift-Command-5**.
2. Click **Record Selected Portion** and drag the frame around what you want.
3. Click **Record**. To stop, click the stop button in the menu bar.
4. Click the thumbnail that appears to trim the recording.

Long demo? [Speed up the video](https://yummyorange.com/blog/speed-up-video-on-mac) before you convert it, so the GIF runs shorter.

## How do you make a GIF smaller?

Convert less video: fewer seconds, fewer pixels and fewer frames per second ([Gifski](https://github.com/sindresorhus/Gifski)).

- **Shorten it.** Keep only the moment that matters.
- **Narrow it.** Half the width means a quarter of the pixels in each frame.
- **Lower the frame rate.** 12 fps stores half the frames of 24 fps.
- **Crop it.** [Crop the video](https://yummyorange.com/blog/crop-video-on-mac) down to the part people need to see.

<!-- UNIQUE INSIGHT: GIF limits taken from each platform's own docs (GitHub Docs, X developer docs, GIPHY developer docs). The research found one ranking page with a platform limits table, and it gave no sources. The 29-second figure is X's recommended 350 frames divided by 12 fps. -->

Check the limit where you're posting:

| Where | Largest GIF | Source |
|---|---|---|
| GitHub issues and comments | 10 MB | [GitHub Docs](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/attaching-files) |
| X | 15 MB (recommended: up to 1280x1080 and 350 frames) | [X developer docs](https://docs.x.com/x-api/media/quickstart/best-practices) |
| GIPHY uploads | 100 MB | [GIPHY developer docs](https://developers.giphy.com/docs/api/endpoint/upload/) |

At 12 fps, X's 350 frames last about 29 seconds.

If the site accepts video, post the MP4 instead. In one example on Google's web.dev, a 3.7 MB GIF came to 551 KB as an MP4 and 341 KB as WebM, about 85% and 91% smaller ([web.dev](https://web.dev/articles/replace-gifs-with-videos)).

![Bar chart of one sample animation: 3.7 MB as a GIF, 551 KB as an MP4 and 341 KB as WebM.](gif-vs-video-size.svg)

*Source: [“Replace animated GIFs with video for faster page loads”](https://web.dev/articles/replace-gifs-with-videos), Houssein Djirdeh and Jeremy Wagner, web.dev. One sample file, not a study.*

![Meme of a sloth in close-up, captioned 'My 4K clip as a GIF' and 'Still loading'.](meme-sloth-gif.jpg)

*Base photo: [“Up-Close Sloth (6854263759)”](https://commons.wikimedia.org/wiki/File:Up-Close_Sloth_(6854263759).jpg) by Marissa Strniste from Upala, Costa Rica, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

## Why does my GIF look grainy?

A GIF's palette holds at most 256 colors. The format fakes the rest with dithering, a pattern of dots, so gradients and camera footage can look banded or speckled ([W3C GIF89a spec](https://www.w3.org/Graphics/GIF/spec-gif89a.txt), [MDN](https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Formats/Image_types)).

![Eadweard Muybridge's photos of a galloping horse, played one after another in a looping GIF.](muybridge-horse.gif)

*A GIF is still frames in a loop. Animation: [“Muybridge race horse animated”](https://commons.wikimedia.org/wiki/File:Muybridge_race_horse_animated.gif) by Eadweard Muybridge, public domain, via Wikimedia Commons.*

- Use a palette made for your clip. The ffmpeg command in Method 5 and the drag-and-drop app both build one.
- In Gifski, raise the quality setting.
- Expect some grain on smooth gradients. That comes from the format's 256-color limit.

## Before you post it

<!-- UNIQUE INSIGHT: Applies the WCAG 2.2 motion and flash rules to GIFs. The research found no ranking page that covers accessibility. -->

- **On a web page, let it stop.** Motion that starts by itself and lasts more than 5 seconds needs a way to pause, stop or hide it ([WCAG 2.2.2](https://www.w3.org/WAI/WCAG22/Understanding/pause-stop-hide.html)). Keep the clip short and set a loop count (in Gifski, Shortcuts or with ffmpeg's `-loop`), or add a pause control. The drag-and-drop app's GIFs loop forever.
- **No fast flashing.** Nothing should flash more than 3 times in a second ([WCAG 2.3.1](https://www.w3.org/WAI/WCAG22/Understanding/three-flashes-or-below-threshold.html)).
- **Someone else's video?** Fair use is decided case by case, and no clip length is automatically safe ([U.S. Copyright Office](https://www.copyright.gov/fair-use/)).

## FAQ

### Can QuickTime Player make a GIF?

No. It can trim (**Edit > Trim**, drag the yellow handles, click **Trim**), but it can't export a GIF ([Apple](https://support.apple.com/guide/quicktime-player/qtpf2115f6fd/mac), [Sindre Sorhus](https://sindresorhus.com/guides/convert-video-to-gif-mac)). Trim there, then convert with any method above.

### Does a GIF keep the sound?

No. GIF is an image format ([MDN](https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Formats/Image_types)), so the sound is dropped. Need sound? Share the video instead, [as an MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac) if the site won't take MOV.

### How long can a GIF be?

As long as the file fits where you post it. The drag-and-drop app sets no limit, but every second adds frames, so check the limits table above.

## The bottom line

Trim first, convert second, and check the file size before you post.

More video guides:

- [Make a screen recording smaller](https://yummyorange.com/blog/reduce-screen-recording-size-on-mac)
- [Compress a video for Discord](https://yummyorange.com/blog/compress-video-for-discord-on-mac)
- [Convert MKV, WebM or AVI to MP4](https://yummyorange.com/blog/convert-video-to-mp4-on-mac)

*Cover photo: [“Zoetrope NN”](https://commons.wikimedia.org/wiki/File:Zoetrope_NN.jpg) by Runner1616, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
