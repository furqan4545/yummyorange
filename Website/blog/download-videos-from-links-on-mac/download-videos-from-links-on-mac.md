---
title: "How to Download Videos on a Mac: YouTube, X and Threads"
description: "Download videos on a Mac from YouTube, X and Threads: a free drag-and-drop app, the built-in screen recorder, Premium buttons or yt-dlp. No converter sites."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/download-videos-from-links-on-mac"
slug: "download-videos-from-links-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An iPhone lying beside a white MacBook and a coffee pot on a light desk."
tags: ["download videos mac", "YouTube", "X (Twitter)", "Threads", "screen recording", "yt-dlp"]
lastUpdated: "2026-12-05"
---

To download videos on a Mac for free, drag the video's link onto a free app and let go on **MP4**. The file lands in your Downloads folder. It works with links from YouTube, X (formerly Twitter) and Threads.

Rather not install anything? Press **Shift-Command-5** and record the video. On macOS 27 or later, the recording can include its sound.

Only after one site? See the guides for [saving X videos](https://yummyorange.com/blog/download-x-twitter-videos-on-mac) and [saving Threads videos](https://yummyorange.com/blog/download-threads-videos-on-mac).

> **Key Takeaways**
>
> - **Free app:** drag the link, press ⇧ Shift, drop it on MP4 or MP3.
> - **Built in:** Shift-Command-5 records what's playing on screen. Its sound needs macOS 27 or later.
> - **YouTube Premium:** downloads play inside YouTube, offline for up to 29 days. Safari isn't on its browser list.
> - **X Premium:** offers Download video, unless the uploader turned it off.
> - **Skip converter sites:** the FBI warned in 2025 that some spread malware.
> - **Save only** your own videos, or ones the owner allows.

## Which method should you use?

<!-- UNIQUE INSIGHT: One comparison of every method across YouTube, X and Threads, showing whether you end up with a file you keep and which macOS each needs. The ranking pages reviewed in the research packet cover YouTube only. -->

Pick by site, then by whether you need a file you can keep.

| Method | YouTube | X | Threads | What you get | Needs |
|---|---|---|---|---|---|
| 1. Free drag-and-drop app | Yes | Yes | Yes | MP4, MP3, M4A or WAV in Downloads | macOS 13+, Apple silicon |
| 2. Screen recording | Yes | Yes | Yes | A .mov on the Desktop, recorded in real time | Built in; macOS 27+ for sound |
| 3. YouTube Premium | Yes | No | No | An offline copy inside YouTube, up to 29 days | Paid plan; Chrome, Edge, Firefox or Opera |
| 4. X Premium | No | If the uploader allows | No | A downloaded video | Paid plan; posts from July 25, 2023 on |
| 5. yt-dlp (Terminal) | Yes | Yes | Not on its site list | A video file | Setup with ffmpeg and deno; macOS 10.15+ |

## Method 1: Drag the link onto a free app

YummyOrange, our free and open-source (MIT) Mac app, saves a video straight from its link. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Open the video or post in your browser.
2. Drag out its address, or drag a link or thumbnail on the page.
3. While dragging, press **⇧ Shift**. The Convert wheel opens under the pointer.
4. Let go on **MP4**. For sound only, choose MP3, M4A or WAV.

![Animated demo on a Mac: a video's link is dragged out of the browser, the Convert wheel opens, and the link is dropped on MP4.](app-demo.gif)

**Check:** the file appears in Downloads, named after the post. It also shows on the app's shelf or Clothesline.

- **First use:** the app asks, then downloads yt-dlp (about 37 MB, checksum-checked).
- **Sign-in-only posts:** it asks every time before using your browser sign-in. Works with Chrome, Edge, Firefox, Brave, Vivaldi or Opera.
- **No upload:** there's no server in between. The video comes straight to your Mac.
- [Download the free app](https://yummyorange.com/#download) or [read the code on GitHub](https://github.com/furqan4545/yummyorange).

## Method 2: Record the screen with Shift-Command-5

<!-- UNIQUE INSIGHT: macOS 27 Golden Gate adds Include System Audio to the Screenshot toolbar (Apple Support 102618, Sept 14, 2026). None of the ranking pages reviewed in the research packet mention it. -->

The Screenshot toolbar built into macOS records whatever plays on screen, including YouTube, X and Threads videos. On macOS 27 Golden Gate or later it can record the video's sound too. Earlier versions offer only a microphone ([Apple Support](https://support.apple.com/102618)).

1. Open the video and pause it at the start.
2. Press **Shift-Command-5**.
3. Click **Record Selected Portion** and fit the frame around the video. On macOS Tahoe 26 or later, **Record Selected Window** also works.
4. Click **Options** and turn on **Include System Audio** (macOS 27 or later).
5. Click **Record**, then play the video.
6. To stop, click the stop button in the menu bar or press **Command-Control-Esc**.

**Check:** "Screen Recording [date] at [time].mov" appears on your Desktop.

- **Real time:** it records at screen resolution while the video plays, so a 10-minute clip takes 10 minutes.
- **Some apps block recording.** Apple's example is its own Apple TV app.
- **QuickTime Player** (File > New Screen Recording, or Control-Command-N) may open this same toolbar, with the same limits.
- **It saves .mov.** Need MP4? [Convert MOV to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac). Extra seconds at either end? [Trim the video](https://yummyorange.com/blog/trim-video-on-mac).

## Method 3: YouTube Premium's Download button

<!-- UNIQUE INSIGHT: YouTube Help lists Chrome, Edge, Firefox and Opera for computer downloads and never says the download is a file you keep. The ranking pages reviewed in the research packet don't flag the missing Safari support. -->

YouTube Premium saves videos for offline viewing on a computer in Chrome, Edge, Firefox or Opera. Safari isn't on the list ([YouTube Help](https://support.google.com/youtube/answer/11977233)).

1. Sign in with your Premium account in one of those browsers.
2. Click **Download** under the video.
3. Watch it later from **Downloads** in YouTube's left menu.

- Downloads play offline for up to 29 days (48 hours in some regions), and only while you're signed in to the same account.
- YouTube's help page talks about watching offline inside YouTube. It never mentions a file you can keep, edit or share.

## Method 4: X Premium's Download video option

X lets Premium and paid-plan subscribers download videos, unless the uploader turned downloads off ([X Help](https://help.x.com/en/using-x/x-videos); [Engadget](https://www.engadget.com/x-blue-subscribers-can-now-download-videos-from-the-website-065336710.html), October 2023).

1. Open the post on X.
2. Click the post's **•••** menu.
3. Choose **Download video**.

- Posts from before July 25, 2023 can't be downloaded.
- Uploader turned downloads off? Ask them for the file.

## Method 5: yt-dlp in Terminal

yt-dlp is a free, open-source command-line downloader (Unlicense). Its supported-sites list includes YouTube and Twitter (X), but has no Threads entry ([yt-dlp](https://github.com/yt-dlp/yt-dlp); [supported sites](https://raw.githubusercontent.com/yt-dlp/yt-dlp/master/supportedsites.md)).

Setup takes some work. Its README asks for:

- **yt-dlp itself:** a standalone build runs on macOS 10.15 or later.
- **ffmpeg,** "for merging separate video and audio files".
- **For full YouTube support:** yt-dlp-ejs plus a JavaScript runtime such as deno.

Then paste a link:

```bash
yt-dlp "PASTE-THE-VIDEO-LINK"
```

**Check:** the video lands in Terminal's current folder (your home folder in a new window).

- Sites change, and downloads can break until yt-dlp catches up. Its own list marks some parts, such as `instagram:user`, as "Currently broken".
- Prefer no Terminal? The app in Method 1 fetches its own copy of yt-dlp on first use.

## Skip "free" online converter sites

The FBI's Denver field office warned in March 2025 that free online converters and download tools can install malware, leading to ransomware or data theft ([FBI](https://www.fbi.gov/contact-us/field-offices/denver/news/fbi-denver-warns-of-online-file-converter-scam)). "The suspect program might claim to be an MP3 or MP4 downloading tool," the FBI wrote, as quoted by [ProVideo Coalition](https://provideocoalition.com/beware-of-scams-from-online-file-converter-tools-warns-the-fbis-denver-field-office).

- [Malwarebytes](https://www.malwarebytes.com/blog/news/2025/03/warning-over-free-online-file-converters-that-actually-install-malware) adds that these tools can harvest passwords, session tokens and crypto wallet details.
- Converter sites also see every link you paste.
- None of the methods above send your link through a converter site.

![Meme of an eagle owl staring sleepily from a branch, captioned: Waiting for the free video converter to finish showing me ads.](meme-owl-converter-ads.jpg)

*Base photo: [“An Indian Rock Eagle Owl staring sleepily (51108748444)”](https://commons.wikimedia.org/wiki/File:An_Indian_Rock_Eagle_Owl_staring_sleepily_(51108748444).jpg) by Hari K  Patibanda, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

## Is it legal to download videos?

It depends on whose video it is and what the site allows. This isn't legal advice.

- **YouTube:** its Terms (US version, effective December 15, 2023) forbid downloading content "except: (a) as expressly authorized by the Service; or (b) with prior written permission from YouTube". They also ban automated access ([YouTube Terms](https://www.youtube.com/static?gl=US&template=terms&hl=en)).
- **X:** its terms have banned crawling or scraping without prior written consent since September 29, 2023 ([TechCrunch](https://techcrunch.com/2023/09/08/x-updates-its-terms-to-ban-crawling-and-scraping)).
- **Fair use:** US courts weigh four factors and "evaluate fair use claims on a case-by-case basis" ([US Copyright Office](https://www.copyright.gov/fair-use/)).
- **Our rule:** save your own posts, or ones the owner allows. Credit the creator, and don't re-upload.

## FAQ

### Can I save a YouTube video as MP3?

Yes. With the app in Method 1, drag the video's address, press ⇧ Shift and let go on **MP3**. Already have the video file? [Convert it to MP3](https://yummyorange.com/blog/video-to-mp3-on-mac).

### Where do downloaded videos go?

- **Method 1:** Downloads, named after the post.
- **Screen recordings:** the Desktop.
- **YouTube Premium:** Downloads, in YouTube's left menu.
- **yt-dlp:** Terminal's current folder.

### Why is my screen recording silent?

Recording a video's sound with Shift-Command-5 needs macOS 27 Golden Gate or later, with **Include System Audio** turned on under Options. Older versions record only a microphone. Using another recording app? Allow it under **System Settings > Privacy & Security > Screen & System Audio Recording** ([Apple Support](https://support.apple.com/guide/mac-help/allow-apps-to-record-your-system-audio-mchl2844ecab/mac)).

## The bottom line

For a file you keep from YouTube, X or Threads, use Method 1 or 2. The Premium buttons cover only their own site, with limits.

More video guides:

- [Save Instagram videos on a Mac](https://yummyorange.com/blog/download-instagram-videos-on-mac)
- [Save TikTok videos on a Mac](https://yummyorange.com/blog/download-tiktok-videos-on-mac)
- [Make a screen recording smaller](https://yummyorange.com/blog/reduce-screen-recording-size-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
