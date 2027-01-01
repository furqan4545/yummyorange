---
title: "iPhone Video Not Playing on Windows? Fix It From Your Mac"
description: "iPhone videos recorded in HEVC often won't play on Windows. Make an H.264 copy on your Mac, or fix the PC with Microsoft's $0.99 extension or free VLC."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/iphone-video-wont-play-on-windows"
slug: "iphone-video-wont-play-on-windows"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An open MacBook and a phone on a wooden table in a kitchen."
tags: ["iPhone video", "HEVC", "H.264", "Windows", "Mac", "video conversion"]
lastUpdated: "2026-12-05"
---

An iPhone video that won't play on Windows is most likely HEVC (H.265). iPhone 7 and later record HEVC when the camera is set to High Efficiency ([Apple](https://support.apple.com/en-us/116944)), and Windows needs Microsoft's HEVC Video Extension to play it ([Microsoft](https://support.microsoft.com/en-us/windows/codecs-in-media-player-d5c2cdcd-83a2-4805-abb0-c6888138e456)).

The fix that needs nothing on the PC: make an H.264 copy on your Mac before you send it. Already sent? The PC can play HEVC with a $0.99 extension or the free VLC player. Other files giving Windows trouble? See [how to convert any file on a Mac](https://yummyorange.com/blog/convert-files-on-mac).

> **Key Takeaways**
>
> - **Cause:** HEVC (H.265) video. Windows' built-in players need Microsoft's $0.99 HEVC Video Extensions.
> - **Fix it before sending:** make an H.264 copy on your Mac with QuickTime Player, Finder or a free converter.
> - **Safest file:** an H.264 MP4 with AAC sound. Windows 11 plays it with nothing to install.
> - **Fix it on the PC:** the $0.99 extension or the free VLC player. Either one fixes only that PC.
> - **Stop new HEVC videos:** iPhone Settings > Camera > Formats > Most Compatible.

## Why won't iPhone videos play on Windows?

HEVC fits the same picture into a smaller file, and Windows' built-in players need a paid add-on to decode it.

- **Half the bitrate:** HEVC matches H.264's perceived quality at about 50% lower bitrate, based on viewing tests ([Fraunhofer HHI](https://www.hhi.fraunhofer.de/en/departments/vca/research-groups/video-coding-technologies/research-topics/past-research-topics/hevc-high-efficiency-video-coding.html); [Ohm, Sullivan et al., IEEE, 2012](https://www.microsoft.com/en-us/research/?p=798952)).
- **Fine on your Mac:** Apple devices play HEVC, so the clip looks normal before you send it ([Apple](https://support.apple.com/en-us/116944)).
- **Extra on Windows:** HEVC Video Extensions cost $0.99 in the US Microsoft Store in December 2026 ([Microsoft Store](https://apps.microsoft.com/detail/9nmzlz57r3t7)).

![Meme of a woman holding her forehead at a laptop, captioned 'Mom sent the birthday video' and 'Windows: 0xc00d5212'.](meme-windows-codec-error.jpg)

*Base photo: [“Frustrated woman working on laptop in a bright kitchen”](https://commons.wikimedia.org/wiki/File:Frustrated_woman_working_on_laptop_in_a_bright_kitchen.jpg) by Shixart1985, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

What the person on Windows sees, according to users in a 2019 [Microsoft Q&A thread](https://learn.microsoft.com/en-us/answers/a/5347404):

- Error **0xc00d5212**, a missing-codec error
- Sound, but a black picture

## Is your video HEVC? Check on your Mac

1. Select the video in Finder. In Photos only? Drag it to the desktop first.
2. Choose **File > Get Info**.
3. Open **More Info** and read **Codecs**.

- **HEVC:** pick a fix below.
- **H.264:** HEVC isn't the problem, so these fixes won't help.

## Which fix should you use?

Fix the file on your Mac when you can't touch the PC. Fix the PC when it's yours.

<!-- UNIQUE INSIGHT: Sender-side (Mac) and receiver-side (Windows) fixes compared in one table; the ranking pages in the December 2026 research packet cover only Windows-side fixes. -->

| Fix | Where | Cost | You get | Best when |
|---|---|---|---|---|
| QuickTime Player export | Mac | Free, built in | H.264 .mov | One clip, nothing to install |
| Finder Encode Selected Video Files | Mac | Free, built in | H.264 copy | Converting straight from Finder |
| Free drag-and-drop app | Mac | Free, open source | H.264 MP4 with AAC sound | You want an MP4 that Windows 11 plays as is |
| HEVC Video Extensions | Windows PC | $0.99 | HEVC plays in Windows' own players | It's your PC |
| VLC | Windows PC | Free | HEVC plays in VLC | It's your PC and you'd rather not pay |
| Most Compatible | iPhone | Free | H.264 recordings from now on | Future videos |

## Fix 1: Export H.264 from QuickTime Player

QuickTime Player comes with every Mac and can re-export the video as H.264 ([Apple QuickTime guide](https://support.apple.com/guide/quicktime-player/export-movies-qtp20e395859/mac)).

1. Open the video in QuickTime Player.
2. Choose **File > Export As** and pick the video's resolution, 4K or 1080p.
3. In the pop-up menu, change **Smaller File Size (HEVC)** to **Greater Compatibility (H.264)**.
4. Click **Save**.

**Check:** Get Info on the copy shows H.264.

- See an HEVC checkbox instead of a menu? Untick it.
- 720p and 480p always export as H.264 ([Apple](https://support.apple.com/en-us/116944)).
- The copy is a .mov, not an MP4. Need an MP4? Use Fix 3.

## Fix 2: Encode it from Finder

Finder can make an H.264 copy without opening any app ([Apple](https://support.apple.com/en-us/116944)).

1. Control-click the video in Finder.
2. Choose **Services > Encode Selected Video Files**.
3. Pick an **H.264** setting that matches the video's resolution.
4. Confirm, and wait for the new copy.

**Check:** Get Info on the new file shows H.264.

- Not in the menu? Users on [Apple Community](https://discussions.apple.com/thread/255433354) say it can be switched off in System Settings > Keyboard > Keyboard Shortcuts > Services.

## Fix 3: Convert to MP4 with a free app

YummyOrange, a free, open-source (MIT) Mac app, turns the video into an H.264 MP4 with AAC sound in one drag. Disclosure: we make it.

1. Open the app. It runs from the menu bar.
2. Video only in Photos? Drag it to the desktop first.
3. Start dragging the .mov, press **⇧ Shift**, and let go on **MP4**.
4. Copy the new **name.mp4** to the PC. The PC needs no add-on.

**Check:** Get Info lists H.264 and AAC under Codecs. Both are on Microsoft's list of formats Windows 11 plays out of the box.

![An iPhone video is dragged on a Mac, and a wheel of formats opens under the pointer, with the pointer on MP4 and MKV, WebM, AVI, WMV, GIF, MP3, M4A and WMA around it.](app-demo.gif)

- Same resolution, a little quality lost.
- Runs on your Mac. Nothing is uploaded.
- Needs macOS 13 Ventura or later on an Apple silicon Mac. About 7 MB.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).
- Comparing options? See these [free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac).

## Fix it on the Windows PC instead

Installing something on a PC fixes only that PC. It suits your own computer, not a relative's.

### Buy HEVC Video Extensions ($0.99)

1. On the PC, open the Microsoft Store and search for **HEVC Video Extensions**.
2. Check that the publisher is **Microsoft Corporation**, then buy it ($0.99 in the US, December 2026).
3. Open the video again.

- Needs Windows 10 build 16299 or later ([Microsoft Store](https://apps.microsoft.com/detail/9nmzlz57r3t7)).
- 4K needs hardware support, such as an Intel 7th-gen Core or newer. Without it, Microsoft says playback "might vary".
- The free "from Device Manufacturer" version is meant for PC makers. Copies on other sites are unofficial and may not work ([Windows Latest](https://windowslatest.com/2025/07/16/can-you-get-hevc-codec-for-free-on-windows-11)). Buy only from Microsoft.

### Or play it in VLC (free)

- VLC plays HEVC on its own. Version 3.0 added HEVC hardware decoding on Windows ([VideoLAN](https://www.videolan.org/vlc/releases/3.0.0.html)).
- Download it only from videolan.org.

## Stop your iPhone recording HEVC

1. Open **Settings > Camera > Formats**.
2. Tap **Most Compatible**.

- New videos record as H.264 and new photos save as JPEG ([Apple](https://support.apple.com/en-us/116944)).
- Videos you already shot stay HEVC.
- New files take more space.
- Importing to a PC over USB? Apple says the iPhone might convert videos to H.264 on the way, unless **Keep Originals** is selected in Settings > Apps > Photos.
- Old photos stuck as HEIC? [Convert HEIC to JPG on a Mac](https://yummyorange.com/blog/heic-to-jpg-on-mac).

## Colours look washed out on Windows?

HDR may be the cause. Users on [Adobe Community](https://community.adobe.com/questions-729/problem-with-viewing-hdr-video-on-windows-10-1392686) and the [Plex forums](https://forums.plex.tv/t/iphone13-hdr-videos-causing-stuttering-and-messed-up-colors-on-windows/838016) report iPhone HDR clips looking washed out in some Windows players and editors.

To record new clips without HDR, turn off **Settings > Camera > Record Video > HDR Video** ([Apple iPhone User Guide](https://support.apple.com/en-us/guide/iphone/iphc1827d32f/26/ios)).

## Will the copy look worse or get bigger?

A little worse, and often bigger.

- Re-encoding can't add detail back. Convert from the original and keep its resolution.
- H.264 needs about twice the bitrate of HEVC for the same look ([Fraunhofer HHI](https://www.hhi.fraunhofer.de/en/departments/vca/research-groups/video-coding-technologies/research-topics/past-research-topics/hevc-high-efficiency-video-coding.html)), so an H.264 copy of equal quality comes out bigger.
- Too big to email? The app's **Compress to…** fits the video to a size in MB. See [how to email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac).

![Bar chart: for the same picture quality, HEVC needs a bitrate of 1x and H.264 about 2x. Approximate, varies by video.](hevc-vs-h264-bitrate.svg)

## Keep private videos off online converters

Uploading a video to an online converter hands a copy to a third party. All three Mac fixes above work on your Mac.

- **Location rides along:** Apple says location is embedded in each photo and video ([Apple Personal Safety guide](https://support.apple.com/guide/personal-safety/manage-location-metadata-in-photos-ips0d7a5df82/web)).
- **On iPhone:** tap Share > Options and turn off Location before sending.
- **In Photos on a Mac:** choose Image > Location > Hide Location.
- **Already a file?** [Remove location and metadata on a Mac](https://yummyorange.com/blog/remove-metadata-on-mac).

## FAQ

### Can I get the HEVC extension for free?

Not through a supported route for most people. A free "from Device Manufacturer" version exists for PC makers, and copies posted elsewhere are unofficial and may not work ([Windows Latest](https://windowslatest.com/2025/07/16/can-you-get-hevc-codec-for-free-on-windows-11)). The Microsoft Store page lists a free trial. VLC is the free alternative.

### Why does Microsoft charge for HEVC?

HEVC is covered by patent pools. [Via LA's HEVC program](https://www.via-la.com/?p=12449) lists Microsoft as a licensee, and [Access Advance](https://accessadvance.com/hevc/) took over that program on 15 December 2025. Windows Latest reads the $0.99 as Microsoft passing royalties on. That's the publication's interpretation, not a Microsoft statement.

### Will email or Messages convert the video for me?

They might. Apple says AirDrop, Messages and email might send a more compatible H.264 copy to devices that can't play HEVC, while iCloud Photos keeps the original format ([Apple](https://support.apple.com/en-us/116944)). To be sure, send an H.264 copy yourself.

## The bottom line

Send an H.264 MP4 and the person on Windows 11 doesn't need to install anything. If you often send videos to Windows, switch your iPhone to Most Compatible.

Related guides:

- [Convert MOV to MP4 on a Mac](https://yummyorange.com/blog/mov-to-mp4-on-mac)
- [Trim a video before sending it](https://yummyorange.com/blog/trim-video-on-mac)
- [Convert MKV, WebM or AVI to MP4](https://yummyorange.com/blog/convert-video-to-mp4-on-mac)

*Menu paths and prices checked against Apple and Microsoft pages, December 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
