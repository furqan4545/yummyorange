---
title: "How to Download Twitter (X) Videos on Mac Without Premium"
description: "Download Twitter (X) videos on a Mac without Premium: a free drag-and-drop app, yt-dlp in Terminal or Shift-Command-5, plus the catch with each."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/download-x-twitter-videos-on-mac"
slug: "download-x-twitter-videos-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A person holding an iPhone in front of an open MacBook on a wooden desk."
tags: ["Twitter", "X", "Mac", "video download", "yt-dlp", "screen recording"]
lastUpdated: "2026-12-05"
---

X's own **Download video** option is only for Premium subscribers, and only on posts where the creator allows it ([Engadget](https://www.engadget.com/x-blue-subscribers-can-now-download-videos-from-the-website-065336710.html)). Without Premium, you still have three free ways on a Mac: drag the post's link into a free app, run yt-dlp in Terminal, or screen-record with Shift-Command-5.

Saving from YouTube or Threads as well? See [how to save videos from links on a Mac](https://yummyorange.com/blog/download-videos-from-links-on-mac).

> **Key Takeaways**
>
> - **Easiest:** drag the post's address, press ⇧ Shift, let go on MP4. The free app needs no X account for public posts.
> - **Terminal:** `brew install yt-dlp ffmpeg`, then `yt-dlp "post link"`.
> - **Built in:** Shift-Command-5 records in real time, and Apple lists system audio only for macOS 27 or later.
> - **X Premium:** Download video works only on posts the creator allows.
> - **Downloader sites:** never give one your X password.

## Which method should you use?

On an Apple silicon Mac, use the free app. On an Intel Mac, or if you're at home in Terminal, use yt-dlp. Screen-record only when a download won't work.

<!-- UNIQUE INSIGHT: One table comparing all five Mac methods, including the macOS 27 system-audio catch for Shift-Command-5 and the creator opt-in for X's own button. The research packet found no ranking page with a short comparison table or the system-audio caveat. -->

| Method | Cost | What you get | Catch |
|---|---|---|---|
| Drag-and-drop app | Free | X's video, as MP4 | macOS 13+, Apple silicon |
| yt-dlp in Terminal | Free | X's video | Typing commands |
| Shift-Command-5 | Built in | A new .mov of your screen | Real time; system audio needs macOS 27+ |
| X's Download video | X Premium | A download from X | Only posts the creator allows |
| Downloader websites | Free | Varies | No safety guarantee |

## Before you start: get the post's link

Every method except screen recording starts from the post itself.

- **Open the post on its own page.** The address reads x.com/name/status/… The app also takes twitter.com and mobile links.
- **Or copy it:** click the share icon under the post, then Copy link.
- **Profiles and t.co short links won't work** in the app. Open the post first.

## Method 1: Drag the link into a free app (easiest)

Drag the post's address, press Shift and drop it on MP4. In YummyOrange, a free, open-source (MIT) Mac app, that's the whole job. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Open the post on x.com in any browser.
2. Start dragging the address out of the address bar.
3. Press **⇧ Shift**. The Convert wheel opens under the pointer.
4. Let go on **MP4** (or MP3 for just the sound).

**Check:** the video lands in your Downloads folder.

![An X post's address is dragged out of a Mac browser's address bar, and pressing Shift opens a wheel under the pointer with MP4 selected and MP3, M4A and WAV around it.](app-demo.gif)

- **No Premium and no X account** needed for public posts.
- **Quality:** the highest X offers, H.264 where there's a choice, not re-encoded.
- **First use:** it asks first, then fetches yt-dlp (about 37 MB, checksum-checked).
- **No middleman:** we run no server. The video comes straight to your Mac.
- **Several videos in one post?** It saves the first one.
- **Intel Mac?** Use Method 2 or 3.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 2: yt-dlp in Terminal

yt-dlp is a free, open-source command-line downloader with its own X extractor ([yt-dlp on GitHub](https://github.com/yt-dlp/yt-dlp)). Homebrew logged 641,528 direct installs of it in the past year ([Homebrew](https://formulae.brew.sh/formula/yt-dlp), December 2026).

Install it once with [Homebrew](https://brew.sh):

```bash
brew install yt-dlp ffmpeg
```

To save a video, go to Downloads and paste the post's link inside quotes:

```bash
cd ~/Downloads
yt-dlp "https://x.com/username/status/1234567890"
```

**Check:** the video appears in Downloads. yt-dlp saves to whichever folder Terminal is in.

- **ffmpeg:** yt-dlp's README says it's "required for merging separate video and audio files".
- **Keep the quotes.** zsh, the Mac's default shell, treats `?` and `&` in links as special characters.
- **Sign-in-only post?** Add `--cookies-from-browser safari` (or `chrome`, `firefox`). This reuses your browser's X login, so run it only on your own Mac.
- **No Homebrew?** The README also lists a standalone macOS build for macOS 10.15 or later.
- **Spaces and broadcasts:** both have their own extractors on yt-dlp's supported-sites list.

## Method 3: Screen-record with Shift-Command-5

Every Mac can record its screen, so this works on any video you can play. It records your screen rather than saving X's file, and it takes as long as the video.

1. Open the post and pause the video at the start.
2. Press **Shift-Command-5**.
3. Choose **Record Selected Portion** and drag the frame around the video. On macOS Tahoe 26 or later, Record Selected Window also works.
4. Click **Options**. On macOS 27 or later, turn on **Include System Audio**.
5. Click **Record**, then play the video.
6. Stop with the Stop button in the menu bar, or press **Command-Control-Esc**.

**Check:** a .mov file appears on your Desktop, the default location ([Apple](https://support.apple.com/en-us/102618)).

- **Sound:** Apple lists Include System Audio only for macOS 27 and later. Earlier versions document microphone audio only, so the clip may come out silent.
- **Some apps block recording**, Apple notes.
- **QuickTime Player:** on newer macOS, File > New Screen Recording opens this same toolbar.
- **Tidy it up:** [crop out the player controls](https://yummyorange.com/blog/crop-video-on-mac), [convert the .mov to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac) or [make the recording smaller](https://yummyorange.com/blog/reduce-screen-recording-size-on-mac).

## Method 4: X's own Download video (Premium only)

Premium subscribers can download a video straight from the post if the creator allows it ([Engadget](https://www.engadget.com/x-blue-subscribers-can-now-download-videos-from-the-website-065336710.html), updated October 2023).

1. Open the post on x.com.
2. Open the post's **•••** menu. Some reports put the option in the full-screen video menu instead.
3. Choose **Download video**.

**No Download video option?** The creator may have turned downloads off, or the post may not qualify.

- **More limits:** search previews of [X's help page on videos](https://help.x.com/en/using-x/x-videos) say videos posted before 25 July 2023 can't be downloaded and that accounts under 18 have downloads turned off. We couldn't load the full page, so check it for the current rules.

![Meme of a ginger cat staring up at a laptop screen, captioned: Finds the perfect clip on X. Download button: Premium only.](meme-cat-x-premium.jpg)

*Base photo: [“Computer Using Cat”](https://commons.wikimedia.org/wiki/File:Computer_Using_Cat.jpg) by EvanLovely from Portland, OR, USA (image on display: Chi King), [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

## Method 5: Downloader websites (be careful)

Sites where you paste a link work in any browser, but nobody vouches for them.

- **Malware:** in March 2025 the FBI's Denver office warned that free online file converters were delivering malware. Malwarebytes has also seen converters push adware and browser hijackers ([Malwarebytes](https://www.malwarebytes.com/blog/news/2025/03/warning-over-free-online-file-converters-that-actually-install-malware)). That warning was about file converters, a related kind of site, not X downloaders specifically.
- **Your X password:** never type it into a downloader site.
- **"Install our app" prompts:** Apple calls the App Store the safest source. For apps from elsewhere, macOS checks for a Developer ID and notarization. Apple says to use **System Settings > Privacy & Security > Open Anyway** only for software you trust ([Apple](https://support.apple.com/en-us/102445)).

## What quality will you get?

A download keeps the video as it was uploaded. A screen recording keeps only what your screen showed.

- **The upload sets the ceiling:** X recommends 1280x720 uploads, and Premium accounts can upload and play back 1080p ([X API docs](https://docs.x.com/x-api/media/quickstart/best-practices)). No method can make a copy sharper than the upload.
- **Screen recordings:** make the player large before you record. A small player gives a small, soft clip.
- **Long videos:** Premium and verified accounts can post up to 125 minutes, and other accounts up to 20 (same X docs). Screen-recording a long video takes its full running time.

## FAQ

### Can I download Twitter videos without X Premium?

Yes. The free app saves public posts with no X account or subscription. yt-dlp and screen recording don't need Premium either. Only X's own Download video does.

### Can I save a video from a protected account?

Only if your account can already see it. The app asks every time before it uses your sign-in from Chrome, Edge, Firefox, Brave, Vivaldi or Opera (not Safari). The owner chose to keep those posts private, so we suggest keeping the copy to yourself.

### Why does an X GIF save as an MP4?

Because it's really a video. TechCrunch reported in 2014 that Twitter turns uploaded GIFs into MP4 videos, so expect an MP4 file. Need a real GIF? [Convert the video to a GIF on your Mac](https://yummyorange.com/blog/video-to-gif-on-mac).

### Can I save just the sound?

Yes. In the app, let go on MP3 instead of MP4. M4A and WAV are on the same wheel. With yt-dlp, run `yt-dlp -x --audio-format mp3 "post link"`.

![The link wheel open on a Mac desktop with the pointer on MP4, and MP3, M4A and WAV arranged around it.](app-still.webp)

Already saved the video? [Convert it to MP3](https://yummyorange.com/blog/video-to-mp3-on-mac).

### Is it legal to download videos from X?

Copyright still applies to saved videos. The creator keeps the copyright. In the US, fair use depends on four factors (purpose, nature, amount and effect on the market) and is decided case by case ([U.S. Copyright Office](https://www.copyright.gov/fair-use/)). X's terms have also banned crawling or scraping without its written consent since 29 September 2023 ([TechCrunch](https://techcrunch.com/2023/09/08/x-updates-its-terms-to-ban-crawling-and-scraping)).

- **Our rule:** save your own posts, or ones the owner allows.
- **Reposting?** Ask first and credit the creator.
- This isn't legal advice.

## Next steps

- [Trim the clip](https://yummyorange.com/blog/trim-video-on-mac) down to the part you need.
- Too big to send? [Compress it for email](https://yummyorange.com/blog/compress-video-for-email-on-mac) or [compress it for Discord](https://yummyorange.com/blog/compress-video-for-discord-on-mac).
- [Save TikTok videos](https://yummyorange.com/blog/download-tiktok-videos-on-mac), [Instagram videos](https://yummyorange.com/blog/download-instagram-videos-on-mac) or [Threads videos](https://yummyorange.com/blog/download-threads-videos-on-mac) on a Mac.

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
