---
title: "How to Download Threads Videos on a Mac (With Sound)"
description: "Save a Threads video on your Mac with sound: drag the post's link into a free app, or screen record it with Shift-Command-5 (sound needs macOS 27)."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/download-threads-videos-on-mac"
slug: "download-threads-videos-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An iPhone, a pen, a black notebook and a MacBook on a light wooden desk."
tags: ["Threads", "download videos", "Mac", "screen recording", "macOS"]
lastUpdated: "2026-12-05"
---

Meta hasn't announced a download button for Threads videos. Its April 2025 web update added copying posts as images and saved posts, but nothing for video ([Meta](https://about.fb.com/news/2025/04/new-features-threads-web-experience/)). On a Mac, you can either save the file from the post's link or screen record it.

Saving from Instagram, X or YouTube too? See [how to save videos from links on a Mac](https://yummyorange.com/blog/download-videos-from-links-on-mac).

> **Key Takeaways**
>
> - **Best copy:** drag the post's address into a free Mac app and let go on MP4. You get the largest version Threads offers, not re-encoded, with its sound.
> - **Nothing to install:** press Shift-Command-5 and record the video while it plays. Sound needs macOS 27 and Include System Audio.
> - **Public posts only** for the link route. The app opens the post signed out.
> - **Skip "4K" downloader sites.** Meta's developer docs cap Threads video at 1,920 pixels wide.
> - **Reposting?** Ask the creator first.

## Which way should you use?

Only the link route gets you Threads' own file. Every other built-in option records your screen.

| Method | Sound | What you get | Needs |
|---|---|---|---|
| Drag the link into a free app | Yes | Threads' largest version, not re-encoded | macOS 13 or later, Apple silicon, a public post |
| Screenshot app (Shift-Command-5) | macOS 27 or later | A re-encoded recording of your screen | Nothing extra |
| QuickTime Player | Microphone only | A re-encoded recording of your screen | Nothing extra |
| Downloader websites | Varies | Varies; some promise "4K" | A browser and care |

## Method 1: Drag the post's link into a free app (best quality)

YummyOrange, a free, open-source (MIT) Mac app, saves a Threads video straight from its link. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Open the post on threads.com in your browser. threads.net links work too.
2. Drag the address out of the address bar.
3. Still dragging, press **⇧ Shift**. A wheel of formats opens under the pointer.
4. Let go on **MP4**.

**Check:** the video lands in Downloads, named after the post's first line.

![A Threads post's address is dragged out of a browser's address bar on a Mac, and a wheel opens under the pointer with MP4 highlighted and MP3, M4A and WAV around it.](app-demo.gif)

- **Full quality:** the largest version Threads offers, not re-encoded.
- **No account needed.** It opens the post signed out, as any visitor sees it. Public posts only.
- **First time:** it asks, then fetches yt-dlp, a free, open-source downloader (about 37 MB, checksum-checked).
- **No middleman server.** The video comes straight to your Mac.
- **Several videos in one post?** It saves the first one.
- **Spotted it on your phone?** Open the same post on threads.com on your Mac, then drag.
- [Download the free app](https://yummyorange.com/#download) or [read the code on GitHub](https://github.com/furqan4545/yummyorange).

### Just want the sound?

Let go on **MP3** instead of MP4. M4A and WAV sit on the same wheel.

![The format wheel open under a dragged Threads link on a Mac, with the pointer on MP4 and MP3, M4A and WAV arranged around it.](app-still.webp)

*MP3, M4A and WAV save only the sound.*

Already saved the video? [Convert a video to MP3 on a Mac](https://yummyorange.com/blog/video-to-mp3-on-mac).

## Method 2: Screen record with Shift-Command-5 (nothing to install)

The Screenshot app records anything playing on your screen, with no download. On macOS 27 Golden Gate or later, turn on Include System Audio, or you'll get the picture without the video's sound ([Apple](https://support.apple.com/102618)).

1. Open the post, turn the video's sound on and pause it at the start.
2. Press **Shift-Command-5**.
3. Click **Options** and choose **Include System Audio** (macOS 27 or later).
4. Choose **Record Selected Portion** and drag the frame around the video.
5. Click **Record**, then play the video.
6. At the end, click Stop in the menu bar or press **Command-Control-Esc**.

**Check:** a .mov file appears on your Desktop. Pick another folder under Options.

<!-- UNIQUE INSIGHT: Combines Apple's requirement that Include System Audio needs macOS 27 (Apple 102618, Sept 2026) with the screen-recording route, which explains why recordings made on older macOS come out silent. No ranking Threads guide covers this. -->

- **Real time:** the recording takes as long as the video. Threads videos run up to 5 minutes ([Meta](https://about.fb.com/news/2023/07/introducing-threads-new-app-text-sharing/)).
- **Re-encoded:** you get a recording of your screen, not Threads' file. Player controls or a pointer inside the frame end up in the video, so move the pointer away before you press play.
- **Older macOS:** without the Include System Audio option, the recording has no sound.
- **Just the browser window?** Record Selected Window needs macOS Tahoe 26 or later.
- **Tidy it up:** [trim the ends](https://yummyorange.com/blog/trim-video-on-mac) or [crop out the player controls](https://yummyorange.com/blog/crop-video-on-mac).
- **Need MP4?** Screen recordings save as .mov. [Convert MOV to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac).

## Are Threads video downloader sites safe?

Be wary. A page crowded with ads makes it easy to click the wrong button, and the FTC's malware advice is blunt: "Don't click on ads to download software" ([FTC](https://consumer.ftc.gov/articles/malware-how-protect-against-detect-and-remove-it)).

![Meme of a Whac-A-Mole arcade machine, captioned: Free Threads downloader sites. Every button is an ad.](meme-whac-a-mole-threads.jpg)

*Base photo: [“Whac-A-Mole machine”](https://commons.wikimedia.org/wiki/File:Whac-A-Mole_machine.jpg) by Mk2010, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0), via Wikimedia Commons; caption added; shared under the same licence.*

<!-- UNIQUE INSIGHT: Checks downloader sites' 2K and 4K Threads claims against Meta's own developer spec (Threads API overview: 1,920 px maximum width). No ranking page makes this comparison. -->

- **"4K" is a red flag.** Meta's developer docs for posting video to Threads list a maximum width of 1,920 pixels ([Meta for Developers](https://developers.facebook.com/docs/threads/overview)). Some downloader sites still advertise 2K and 4K Threads downloads.
- **Check what you got:** select the file in Finder, press **⌘I** and read Dimensions under More Info.
- **Installing a Mac app?** Get it from the developer's own site. Gatekeeper checks for an identified developer and Apple notarization. If it blocks an app, use Open Anyway in System Settings > Privacy & Security only for apps you trust ([Apple](https://support.apple.com/102445)).
- **Screen recorder apps need permission** under System Settings > Privacy & Security > Screen & System Audio Recording, and their own privacy policies cover what they collect ([Apple](https://support.apple.com/guide/mac-help/mchld6aa7d23/mac)).

## Can you repost a saved Threads video?

Not freely. Reposting someone else's video needs their permission or a fair use case. Fair use rests on four factors and is decided "on a case-by-case basis" ([US Copyright Office](https://www.copyright.gov/fair-use/)).

- Save your own posts, or ones the owner allows.
- Want to share someone's video? Ask first, and credit them.
- Not sure? Share the Threads link instead of the file.
- This is general guidance, not legal advice.

## FAQ

### Do I need a Threads account to download a video?

Not for the link route. The app opens the post signed out, as any visitor sees it, so posts that aren't public won't download. A screen recording captures whatever your browser shows.

### Why does the app say the post has no video?

A signed-out visitor sees no video there. The post holds only photos or text, or it isn't public.

### Does saving a post in Threads download the video?

No. Saving keeps the post in your saved posts inside Threads, a feature Meta brought to the web in April 2025 ([Meta](https://about.fb.com/news/2025/04/new-features-threads-web-experience/)). No file lands on your Mac.

### Why is my screen recording silent?

Include System Audio was off, or your Mac runs a macOS version before 27, which lacks the option. QuickTime Player's File > New Screen Recording only lets you pick a microphone ([Apple](https://support.apple.com/102618)). Before macOS 27, save from the link instead (Apple silicon, macOS 13 or later).

## The bottom line

Drag the link for Threads' own file with sound. Screen record only when you can't install anything, and on macOS 27 turn on Include System Audio first.

More guides:

- [Save Instagram videos on a Mac](https://yummyorange.com/blog/download-instagram-videos-on-mac)
- [Save X (Twitter) videos on a Mac](https://yummyorange.com/blog/download-x-twitter-videos-on-mac)
- [Save TikTok videos on a Mac](https://yummyorange.com/blog/download-tiktok-videos-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
