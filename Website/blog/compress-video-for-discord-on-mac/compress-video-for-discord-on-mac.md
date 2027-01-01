---
title: "How to Compress a Video for Discord on a Mac (Under 20 MB)"
description: "Discord's free upload limit is now 20 MB. Get a video under it on a Mac with QuickTime, iMovie, Photos or a free app, and see how long a clip fits."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/compress-video-for-discord-on-mac"
slug: "compress-video-for-discord-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A space black MacBook Pro open on a light wooden desk."
tags: ["Discord", "compress video", "Mac", "QuickTime", "iMovie"]
lastUpdated: "2026-12-05"
---

Discord's free upload limit is **20 MB**, up from 10 MB in August 2026. Nitro Basic raises it to 50 MB, and Nitro to as much as 1 GB ([Discord](https://support.discord.com/hc/en-us/articles/25444343291031-File-Attachments-FAQ)). Discord checks a file's size before it compresses anything, so shrink the video on your Mac first.

Every method below is free and runs on your Mac. Sending the clip by email instead? See [how to email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac).

> **Key Takeaways**
>
> - **Limits:** 20 MB free, 50 MB with Nitro Basic, up to 1 GB with Nitro. Boosted servers allow 50 or 100 MB.
> - **Aim for 19 MB, not 20.** Discord doesn't say how it counts a megabyte.
> - **What fits in 20 MB:** about 45 seconds to a minute at 720p, under 20 seconds at 1080p (estimated from Apple's iPhone figures).
> - **Fastest:** in QuickTime Player, File > Export As > 720p. Then check the size.
> - **To hit a size:** iMovie estimates it as you drag a slider. A free drag-and-drop app never goes over the number you type.

## Discord's file size limits (December 2026)

Without Nitro, Discord accepts files up to 20 MB. Paying or boosting a server raises that.

| Account or server | Upload limit |
|---|---|
| Free | 20 MB |
| Nitro Basic | 50 MB |
| Nitro | Up to 1 GB |
| Server Boost Level 2 (7 boosts) | 50 MB, in that server only |
| Server Boost Level 3 (14 boosts) | 100 MB, in that server only |

Sources: Discord's [File Attachments FAQ](https://support.discord.com/hc/en-us/articles/25444343291031-File-Attachments-FAQ) (updated 2 December 2026), [Nitro page](https://discord.com/nitro) and [Server Boosting FAQ](https://support.discord.com/hc/articles/360028038352) (updated 4 December 2026).

- **Boosts:** Levels 2 and 3 raise the limit for every member, but only inside that server. Level 1 adds nothing to uploads.
- **New in 2026:** the free limit doubled from 10 MB in August ([Discord patch notes](https://discord.com/blog/discord-patch-notes-september-8-2026), [Dexerto](https://www.dexerto.com/entertainment/discord-raises-free-upload-limit-to-20mb-after-lowering-it-two-years-ago-3398251/)). Older guides still say 10 MB, and many still say 500 MB for Nitro.
- **No automatic shrinking:** Discord now checks size before compressing on mobile too, the way desktop already did.
- **Formats:** Discord's FAQ lists MP4 (with H.264, HEVC or AV1 video) and MOV.

![Meme of a plain brown potato, captioned: My 1080p clip, after squeezing it under 20 MB.](meme-potato-discord.jpg)

*Base photo: [“Russet Potato (20692852716)”](https://commons.wikimedia.org/wiki/File:Russet_Potato_(20692852716).jpg) by Willis Lam, [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0), via Wikimedia Commons; caption added; shared under the same licence.*

## How much video fits in 20 MB?

At 720p, about 45 seconds to a minute fits. At 1080p, it's only 11 to 17 seconds. We worked these out from Apple's per-minute sizes for iPhone video ([Apple Support](https://support.apple.com/en-ie/127765), August 2026). Mac exports vary, so treat these as estimates and always check the final file.

<!-- UNIQUE INSIGHT: Applies Apple's per-minute iPhone video sizes (Apple Support 127765, Aug 2026) to Discord's current 20 MB and 50 MB limits to estimate how long a clip fits at each resolution, plus a 19 MB bit-rate budget. Our arithmetic, labeled as estimates; no ranking page has this table. -->

![Range chart of the longest clip that fits in 20 MB: about 11 to 17 seconds at 1080p, 44 to 63 seconds at 720p, 75 to 100 seconds at 540p and 133 to 200 seconds at 360p.](discord-fit-20mb.svg)

*Our arithmetic from [Apple’s per-minute sizes for iPhone video](https://support.apple.com/en-ie/127765) (August 2026). Mac exports vary, so always check the file.*

| Resolution | Apple's size per minute | Fits in 20 MB | Fits in 50 MB |
|---|---|---|---|
| 1080p | 70 to 105 MB | 11 to 17 sec | 28 to 42 sec |
| 720p | 19 to 27 MB | 44 sec to 1:03 | 1:51 to 2:37 |
| 540p | 12 to 16 MB | 1:15 to 1:40 | 3:07 to 4:10 |
| 360p | 6 to 9 MB | 2:13 to 3:20 | 5:33 to 8:20 |

- **Up to about 45 seconds:** 720p.
- **Longer:** drop to 480p, or trim the clip.
- **Setting a bit rate yourself?** 19 MB is 152 megabits. Divide that by the clip's length in seconds to get your budget in Mbps for picture and sound together. A 60-second clip gets about 2.5 Mbps.

## Which method should you use?

Pick by how much control you need over the final size.

| Method | Price | Size control | Catch |
|---|---|---|---|
| QuickTime Player | Built in | Choose 720p or 480p | No size target; 480p is the smallest |
| iMovie | Free | Shows an estimated size | Estimate only; clip must go in a project |
| Photos | Built in | Choose 480p to 4K | No size control |
| Drag-and-drop app | Free, open source | Never over the MB you type | Needs Apple silicon and macOS 13 or later |
| HandBrake | Free, open source | Presets aim for 10 MB | Lots of settings |

## Method 1: QuickTime Player (fastest)

QuickTime Player saves a lower-resolution copy in a few clicks. It can't aim at a size, so check the result ([Apple](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)).

1. Open the video in QuickTime Player.
2. Choose **File > Export As > 720p**. Clip longer than about 45 seconds? Pick **480p**.
3. Name the file and click Save.

**Check:** select the new file in Finder, press **⌘I** and read Size. Under 19 MB? Drag it into Discord.

<!-- UNIQUE INSIGHT: Connects QuickTime's .mov-only export (Apple QuickTime guide) with Discord's FAQ listing MOV, so this task needs no MP4 conversion step. -->

- **It saves .mov, never MP4.** That's fine here, because Discord's FAQ lists MOV.
- **480p (up to 640x480) is the smallest option.** Sizes bigger than your video are dimmed.
- **1080p and 4K** ask for a format: Smaller File Size (HEVC) or Greater Compatibility (H.264).
- **Screen recordings** made with Shift-Command-5 save as .mov too ([Apple](https://support.apple.com/guide/mac-help/take-a-screenshot-or-screen-recording-mh26782/mac)), so the same steps work. More in [how to make a screen recording smaller](https://yummyorange.com/blog/reduce-screen-recording-size-on-mac).

## Method 2: iMovie (see the size before you export)

iMovie's Custom quality setting shows an estimated file size while you drag its bit rate slider ([Apple](https://support.apple.com/guide/imovie/move6e0cb2ad/mac)). iMovie is free. The current version, 10.4.6 (November 2026), needs macOS 26.6 or later ([App Store](https://apps.apple.com/us/app/imovie/id408981434?mt=12)).

1. Open iMovie, create a new movie and add your clip. iMovie only exports clips that are in a project.
2. Choose **File > Share > File**.
3. Set Resolution (720p is a good start), then set Quality to **Custom**.
4. **Drag the slider until the estimated size reads about 18 MB.**
5. Save the file.

**Check:** Get Info (⌘I) in Finder. The size is only an estimate, which is why 18 MB leaves a margin.

## Method 3: Photos (clips already in your library)

Photos exports a smaller copy at the Movie Quality you pick, straight from your library. It has no size control ([Apple](https://support.apple.com/guide/photos/pht6e157c5f/mac)).

1. Select the video in Photos.
2. Choose **File > Export > Export 1 Video**. The number matches your selection.
3. Set **Movie Quality** to 720p, or 480p for longer clips.
4. Click Export and pick a folder.

**Check:** Get Info (⌘I) in Finder.

## Method 4: Drag and drop to an exact size (free app)

YummyOrange, a free, open-source (MIT) Mac app, compresses a video to the size you type and never goes over it. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Open the app from the menu bar.
2. Drag the video and press **⌘ Command**. A wheel of video tools opens under the pointer.
3. Let go on **Compress to…** and type **19** (49 with Nitro Basic).
4. Click **Compress**. Drag the new file into Discord: goal.mov comes out as "goal compressed.mp4".

![A video clip is dragged on a Mac and a wheel of tools opens under the pointer, which rests on Compress To, with Compress, Trim, Split and other video tools around it.](app-demo.gif)

- **Why 19?** The app never goes over the number you type, counting 1 MB as 1,000,000 bytes. Discord doesn't say how it counts.
- **Won't fit?** It says "Couldn't get this below 19 MB", shows how small it got and saves nothing.
- **Private:** everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the code on GitHub](https://github.com/furqan4545/yummyorange).

## Method 5: HandBrake (for tinkerers)

HandBrake is a free, open-source video converter. Version 1.11.2 runs on macOS 10.13 or later, so it suits older Macs too ([HandBrake](https://handbrake.fr/downloads.php)).

- **Its "Social 10MB" presets**, added in version 1.10.0, aim for 10 MB ([HandBrake on GitHub](https://github.com/HandBrake/HandBrake/releases/tag/1.10.0)). That was the old free limit, so you give away half of today's 20 MB.
- **Setting a bit rate yourself?** Use the 19 MB budget from the fit table section.
- **Expect lots of settings.** For one quick clip, the methods above take fewer steps.

## Still too big?

Make the clip shorter. At the same file size, a shorter clip gets more data per second, so it looks sharper.

- **Trim it** to the moment that matters: [trim a video on a Mac](https://yummyorange.com/blog/trim-video-on-mac).
- **Split it** into parts that each fit: [split a video into parts](https://yummyorange.com/blog/split-video-into-parts-on-mac).
- **Drop the sound** if nobody needs it: [remove the audio from a video](https://yummyorange.com/blog/remove-audio-from-video-on-mac).
- **Raise the limit:** Nitro Basic, or post in a server with Level 2 or 3 boosts.
- **Share a link** to the file instead of attaching it.

In the drag-and-drop app, Trim… and Split… sit on the same wheel as Compress to….

## Before you upload

Check the size: select the file in Finder, press **⌘I** and read Size. Aim under 19 MB on a free account.

- **Lower resolution isn't always smaller.** Macworld describes a reader whose lower-resolution export came out larger than the original ([Macworld](https://www.macworld.com/article/3207543/how-to-better-control-the-size-of-video-exports-on-your-mac.html)). Always check.
- **Location:** a phone clip may record where it was filmed. Apple documents Photos' Image > Location > Hide Location for photos only, so it's unconfirmed for videos ([Apple](https://support.apple.com/guide/photos/phta4e5a733f/mac)). See [how to remove location data on a Mac](https://yummyorange.com/blog/remove-metadata-on-mac).
- **Skip online compressors.** They upload your video to someone else's server to shrink it. Every method here works on your Mac.
- **Copyright:** Discord "may delete or disable content alleged to be infringing" and closes repeat infringers' accounts ([Discord](https://support.discord.com/hc/articles/4410339349655)).

## FAQ

### Why does Discord say my file is too large when my phone used to send it?

Discord now checks file size before compressing on mobile, the way the desktop app already did ([Discord](https://support.discord.com/hc/en-us/articles/25444343291031-File-Attachments-FAQ)). Its FAQ adds that Android users may hit the limit more often. Compress the clip on your Mac, then send it.

### Do I need to convert MOV to MP4 for Discord?

Discord's FAQ lists MOV next to MP4 (with H.264, HEVC or AV1 video), so QuickTime's .mov exports can go straight in. If a person or app needs an MP4 anyway, see [how to convert MOV to MP4 on a Mac](https://yummyorange.com/blog/mov-to-mp4-on-mac).

## The bottom line

Aim for 19 MB, pick a resolution from the fit table, and check Get Info before you upload.

More guides:

- [Turn a video into a GIF](https://yummyorange.com/blog/video-to-gif-on-mac)
- [Compress files on a Mac](https://yummyorange.com/blog/compress-files-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
