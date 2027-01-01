---
title: "How to Download TikTok Videos on a Mac: 5 Free Ways"
description: "Download TikTok videos on a Mac: drag the link into a free app, AirDrop from your iPhone, use tiktok.com, screen record with sound (macOS 27) or use yt-dlp."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/download-tiktok-videos-on-mac"
slug: "download-tiktok-videos-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A MacBook Air on a desk by a window, with an iPhone and a pen pot beside it."
tags: ["TikTok", "Mac", "video download", "AirDrop", "screen recording"]
lastUpdated: "2026-12-05"
---

To download a TikTok video on a Mac, drag its address into a free Mac app and let go on MP4. With an iPhone, tap TikTok's **Save video** and AirDrop the file over. A screen recording, tiktok.com and Terminal work too.

Saving from YouTube, X or Threads as well? See [how to save videos from links on a Mac](https://yummyorange.com/blog/download-videos-from-links-on-mac).

> **Key Takeaways**
>
> - **Mac only:** in a free drag-and-drop app, drag the video's address, press Shift and let go on MP4. Let go on MP3, M4A or WAV for just the sound.
> - **With an iPhone:** in TikTok, tap Share > Save video, then AirDrop it. The file lands in the Mac's Downloads folder.
> - **Screen recording:** Shift-Command-5 records anything you can play. Recording the Mac's own sound needs macOS 27 or later.
> - **No Save video button:** downloads are off. Creators can turn them off, and TikTok blocks them for accounts under 16.
> - **Skip downloader extensions:** in April 2026, LayerX found at least 12 fake TikTok downloaders for Chrome and Edge, with more than 130,000 users.

## Which method should you use?

All five are free. They differ in what you need and what you get.

| Method | Needs | You get | Catch |
|---|---|---|---|
| Drag the link into a free app | macOS 13+, Apple silicon | MP4, or just the sound | Fetches yt-dlp (about 37 MB) on first use |
| iPhone Save video + AirDrop | iPhone with TikTok | Watermarked video | Missing when downloads are off |
| Download video on tiktok.com | A browser | Watermarked video | Not on every video; TikTok doesn't document it |
| Screen recording | macOS 27+ for system sound | .mov file | Real time; a re-encoded copy |
| yt-dlp in Terminal | Homebrew | The video file | Command line; can break when TikTok changes |

## Method 1: Drag the link into a free app

YummyOrange is a free, open-source (MIT) Mac app that saves a TikTok from its link. Disclosure: we make it. It needs macOS 13 Ventura or later, an Apple silicon Mac and about 7 MB of space.

1. Open the video on tiktok.com.
2. Drag the address out of the address bar.
3. While dragging, press **⇧ Shift**. The Convert wheel opens under the pointer.
4. Let go on **MP4**.

**Check:** the video appears in Downloads, named after the video.

![A TikTok link is dragged from a browser's address bar on a Mac, Shift opens a wheel of formats under the pointer, and the link is dropped on MP4.](app-demo.gif)

- **Just the sound:** let go on MP3, M4A or WAV. Already have the video? [Convert video to MP3](https://yummyorange.com/blog/video-to-mp3-on-mac).
- **Short links work:** `tiktok.com/t/…`, `vm.tiktok.com` and `vt.tiktok.com`, plus full `tiktok.com/@name/video/…` links.
- **First use:** the app asks, then fetches yt-dlp (about 37 MB, checksum-checked).
- **No middleman:** nothing is uploaded and the app has no server. The video comes straight to your Mac.
- **Fair play:** save only your own posts, or ones the owner allows.
- [Download the free app](https://yummyorange.com/#download) or [read the code on GitHub](https://github.com/furqan4545/yummyorange).

## Method 2: Save on your iPhone, then AirDrop it

TikTok's own **Save video** button puts the clip in your iPhone's Photos. AirDrop then moves it to the Mac.

1. In the TikTok app, tap **Share**, then **Save video**.
2. In Photos, open the video and tap **Share > AirDrop**.
3. Pick your Mac.

**Check:** the video lands in the Mac's Downloads folder. If both devices use the same Apple Account, the Mac accepts it automatically ([Apple](https://support.apple.com/guide/mac-help/mh35868/mac)).

- **No AirDrop?** Use iCloud Photos. On the Mac, go to System Settings > [your name] > iCloud > Photos > Sync this Mac. On Sonoma or earlier, Photos sits under "Apps Using iCloud" ([Apple](https://support.apple.com/en-us/108782)). It uses your iCloud storage.
- **Watermark:** the saved copy shows a bouncing TikTok logo and the creator's username ([Buffer](https://buffer.com/resources/remove-tiktok-watermark/), May 2024).

## Method 3: Use Download video on tiktok.com

Third-party guides report a **Download video** item in the right-click menu on tiktok.com. TikTok doesn't document it, so it may not be there.

1. Open the video on tiktok.com.
2. Control-click (or right-click) the video.
3. Choose **Download video**.

**Check:** the file lands in your browser's download folder, usually Downloads.

- It isn't shown on every video, and the file is watermarked ([Descript](https://www.descript.com/blog/article/how-to-download-tiktok-videos); [Make Tech Easier](https://maketecheasier.com/?p=421950)).

## Method 4: Screen record it, with sound

A screen recording saves anything you can play. Since macOS 27 Golden Gate, the built-in Screenshot app can record the Mac's own sound too ([Apple](https://support.apple.com/en-us/102618), September 2026).

1. Open the video in your browser and pause it.
2. Press **Shift-Command-5**.
3. Click Record Selected Portion and drag the frame around the video.
4. Click **Options**, then **Include System Audio**.
5. Click **Record** and play the video.
6. Stop with **Command-Control-Esc**.

**Check:** you get a .mov file (H.264, or HEVC for HDR video).

- **Real time:** a 3-minute TikTok takes 3 minutes to record.
- **A copy, not the original:** the video is re-encoded from your screen.
- **Before macOS 27:** the Screenshot app recorded the microphone, not the Mac's own sound.
- **Next:** [convert the MOV to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac) or [trim the ends](https://yummyorange.com/blog/trim-video-on-mac).

![Meme of a tortoise's face in close-up, captioned: Screen recording a 3-minute TikTok. Takes exactly 3 minutes.](meme-tortoise-tiktok.jpg)

*Base photo: [“Close-up face view of a Madagascar tortoise in the Palmarium Manambato reserve, Madagascar”](https://commons.wikimedia.org/wiki/File:Close-up_face_view_of_a_Madagascar_tortoise_in_the_Palmarium_Manambato_reserve,_Madagascar.jpg) by Andrinivo, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0), via Wikimedia Commons; caption added; shared under the same licence.*

## Method 5: Use yt-dlp in Terminal

yt-dlp is a free command-line downloader with TikTok on its supported-sites list ([yt-dlp](https://github.com/yt-dlp/yt-dlp/blob/master/supportedsites.md)). It's the same tool the app in Method 1 fetches on first use.

Install it with [Homebrew](https://formulae.brew.sh/formula/yt-dlp), then give it the video's link:

```bash
brew install yt-dlp
yt-dlp "https://www.tiktok.com/@name/video/1234567890"
```

**Check:** the video saves to Terminal's current folder (your home folder in a new window).

- yt-dlp marks TikTok sound, tag and effect pages as "Currently broken". Stick to single video links.
- It can break when TikTok changes its site. Run `brew upgrade yt-dlp` and try again.

## Why is "Save video" missing?

Downloads are off for that video. The button disappears when the creator turns downloads off ([Descript](https://www.descript.com/blog/article/how-to-download-tiktok-videos)).

- **Teen accounts:** TikTok says downloads are "permanently disabled" for users under 16. Users aged 16 and 17 confirm in a pop-up before others can download their videos (TikTok Newsroom, [January 2021](https://newsroom.tiktok.com/strengthening-privacy-and-safety-for-youth?lang=en) and [August 2021](https://newsroom.tiktok.com/furthering-our-safety-and-privacy-commitments-for-teens-on-tiktok-us?lang=en)).
- **What to do:** ask the creator for the file. Turning downloads off is their call, so respect it.

## Watermarks, reposting and TikTok's Terms

Reposting someone's TikTok needs their permission or a valid legal exception ([TikTok copyright policy](https://support.tiktok.com/legal/copyright-policy?lang=en)).

- **Fair use (US):** judged case by case on four factors: purpose, nature, amount used and market effect ([U.S. Copyright Office](https://www.copyright.gov/fair-use/)).
- **TikTok's US Terms** (updated July 15, 2026) give you a license to "access, reproduce... download" content "in accordance with these Terms." They also bar using "any automated system or software" to "extract any data or content" without written approval from TikTok USDS Joint Venture ([TikTok](https://www.tiktok.com/legal/page/us/terms-of-service/en)). Keep that clause in mind with any third-party downloader, ours included.
- **Not legal advice:** when in doubt, ask the owner.

## Are TikTok downloader extensions safe?

Some aren't. In the April 2026 "StealTok" campaign, security firm LayerX found at least 12 Chrome and Edge extensions posing as TikTok downloaders. They reached more than 130,000 users and collected device-fingerprinting data ([eSecurity Planet](https://www.esecurityplanet.com/threats/130k-users-compromised-by-stealtok-campaign-that-uses-fake-tiktok-downloaders/), April 21, 2026).

Before you install any downloader, we recommend checking:

- **Where the video goes:** straight to your Mac, or through someone else's server?
- **What access it asks for:** saving one video shouldn't need access to every site you visit.
- **Whether the code is public:** anyone can inspect open-source tools.

## FAQ

### Can I download a TikTok without the watermark?

TikTok's own Save video adds one: a bouncing logo plus the creator's username. Creators can download their own clips without it once they're posted ([Social Media Today](https://www.socialmediatoday.com/news/tiktok-updates-option-to-download-clips-without-watermark/720401/), July 2024). Reposting anyone else's video needs their permission anyway.

### Where do downloaded TikTok videos go on a Mac?

- **Drag-and-drop app:** Downloads, named after the video.
- **AirDrop:** Downloads.
- **tiktok.com:** your browser's download folder.
- **Screen recording:** the folder set under Options > Save to.
- **yt-dlp:** Terminal's current folder.

### Can I save a TikTok that needs a sign-in?

Yes, with the drag-and-drop app, if you're signed in to TikTok in Chrome, Edge, Firefox, Brave, Vivaldi or Opera. It asks every time before using your sign-in.

## Bottom line

Save only what the creator allows, and keep their credit if you share it.

Related guides:

- [Save Instagram videos on a Mac](https://yummyorange.com/blog/download-instagram-videos-on-mac)
- [Save X (Twitter) videos on a Mac](https://yummyorange.com/blog/download-x-twitter-videos-on-mac)
- [Turn a video into a GIF on a Mac](https://yummyorange.com/blog/video-to-gif-on-mac)

*Written by the YummyOrange team, which makes the app in Method 1. Last updated December 5, 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
