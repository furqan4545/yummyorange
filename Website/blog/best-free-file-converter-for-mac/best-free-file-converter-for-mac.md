---
title: "Best Free File Converters for Mac: Pick by File Type"
description: "Best free file converters for Mac by file type: images, video, audio, documents and ebooks, with each app's limits, privacy trade-offs and Intel warnings."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/best-free-file-converter-for-mac"
slug: "best-free-file-converter-for-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An iPhone 13 Pro lying on a MacBook Pro keyboard, lit in orange and red."
tags: ["file converter", "Mac apps", "free software", "open source", "video converter", "image converter"]
lastUpdated: "2026-12-05"
---

The best free file converter for Mac depends on the file. Your Mac already converts pictures and documents with Finder, Preview and Pages. For video, audio and ebooks, a free app does the job well.

Disclosure: we make YummyOrange, one of the apps below. Every other pick links to its official site. We checked prices, versions and limits on those sites and in Apple's guides in December 2026. We didn't run speed tests. Need the basics first? Start with [how to convert files on a Mac](https://yummyorange.com/blog/convert-files-on-mac).

> **Key Takeaways**
>
> - **Images:** Finder's Convert Image or Preview. Nothing to install.
> - **Video:** HandBrake. Free, open source, with presets.
> - **Audio:** Shutter Encoder, or FFmpeg if you're happy in Terminal.
> - **Documents and ebooks:** Pages or LibreOffice, and calibre for ebooks.
> - **Every file type, one drag:** YummyOrange (free, open source, ours).
> - **Online converters upload your file.** The desktop apps here don't.
> - **Intel-only apps** lose Rosetta from macOS 28, apart from some older games (Apple).

## Free Mac file converters compared

Most free converters handle one or two file types well, so pick the app that matches the files you convert most.

| Tool | Converts | Price and licence | Catch |
|---|---|---|---|
| [Finder Convert Image](https://support.apple.com/guide/mac-help/mchl97ff9142/mac) | Images | Built in | Format and size only |
| [Preview](https://support.apple.com/guide/preview/prvw1012/mac) | Images, PDF | Built in | Images and PDFs only |
| [Pages](https://support.apple.com/guide/pages/tance1161f26/mac) | Documents to PDF, Word, EPUB, TXT, RTF | Free from Apple | Page-layout docs can't export to TXT or RTF |
| [HandBrake](https://handbrake.fr/downloads.php) | Video | Free, open source (GPLv2) | Video only |
| [Shutter Encoder](https://www.shutterencoder.com/) | Video, audio, images (RAW, JPEG XL) | Free, donations welcome | Apple silicon only, macOS 11.3+ |
| [VLC](https://www.videolan.org/vlc/download-macosx.html) | Video, audio (a side feature) | Free, open source | A player first, with few conversion settings |
| [FFmpeg](https://ffmpeg.org/) | Almost any audio or video | Free, open source (LGPL 2.1+) | Command line only |
| [XnConvert](https://www.xnview.com/en/xnconvert/) | Images in batches: reads 500+ formats, writes about 70 | Free for private and educational use | Business licence from EUR 15; no video or documents |
| [LibreOffice](https://www.libreoffice.org/download/download-libreoffice/) | Office documents to and from DOCX, PDF and more; Markdown in 26.8 | Free, open source (MPL 2.0) | Documents only |
| [calibre](https://calibre-ebook.com/download_osx) | Ebooks, dozens of formats | Free, open source (GPL v3) | Needs macOS 14+; can't open DRM-protected books |
| [CloudConvert](https://cloudconvert.com/pricing) | Many formats, in a browser | Free tier: 10 conversions a day | Uploads your files; 1 GB limit |
| [YummyOrange](https://github.com/furqan4545/yummyorange) | Images (RAW too), video, audio, PDFs, documents | Free, open source (MIT) | Apple silicon, macOS 13+; no presets; we make it |

## Images: Finder and Preview already do it

macOS converts photos and screenshots without a download.

- **Finder:** select the files, Control-click, then choose Quick Actions > Convert Image (on newer macOS, look under More). Pick a format and size ([Apple](https://support.apple.com/guide/mac-help/mchl97ff9142/mac)).
- **Batches:** it converts a whole selection and keeps the originals ([MacRumors](https://www.macrumors.com/how-to/convert-images-macos-finder/)).
- **Same menu:** Create PDF and Remove Background sit right beside it.

- **Preview:** File > Export saves HEIC, JPEG, JPEG-2000, OpenEXR, PDF, PNG or TIFF. JPEG and JPEG-2000 get a quality slider ([Apple](https://support.apple.com/guide/preview/prvw1012/mac)).
- **Hidden formats:** Option-click the Format menu to see older ones.

- **Hundreds of files or rare formats:** XnConvert, free for private use.
- **iPhone photos:** AirDrop, Messages and email may convert HEIC to JPEG on their own when the other device can't read HEIC ([Apple](https://support.apple.com/en-us/116944)).

Converting iPhone photos? Follow the [HEIC to JPG guide for Mac](https://yummyorange.com/blog/heic-to-jpg-on-mac).

## Video: HandBrake is the best free pick

HandBrake is the best free video converter for Mac if you convert video often. Its presets pick the settings for you.

- **HandBrake:** free and open source (GPLv2). Version 1.11.2 came out in June 2026 ([GitHub](https://github.com/HandBrake/HandBrake/releases)) and runs on macOS 10.13 or later.
- **Video only:** it can't make audio-only files and doesn't handle images or documents.
- **One quick copy:** Finder's Encode Selected Video Files (Control-click the video, then Services) is already on your Mac.
- **Video, audio and images in one app:** Shutter Encoder. Apple silicon only, macOS 11.3 or later.
- **Already have VLC?** It converts too, with few settings.
- **Terminal users:** FFmpeg converts almost any audio or video.

Stuck with an MKV, WebM or AVI? See [how to convert them to MP4 on a Mac](https://yummyorange.com/blog/convert-video-to-mp4-on-mac).

## Audio: Shutter Encoder or FFmpeg

HandBrake can't make audio-only files, so sound needs another tool.

- **Shutter Encoder:** a free app that converts audio as well as video and images.
- **FFmpeg:** one Terminal line per file, for example `ffmpeg -i song.m4a song.mp3`. If you use Homebrew, `brew install ffmpeg` installs it.

Want just the sound from a video? See [how to convert video to MP3 on a Mac](https://yummyorange.com/blog/video-to-mp3-on-mac). Need MP3s from Apple's M4A files? See [M4A to MP3 on a Mac](https://yummyorange.com/blog/m4a-to-mp3-on-mac).

## Documents and ebooks: Pages, LibreOffice and calibre

Pages already exports to the formats most people need.

- **Pages:** File > Export To offers PDF, Word, EPUB, plain text, RTF, images and Pages '09. Page-layout documents can't export to plain text or RTF ([Apple](https://support.apple.com/guide/pages/tance1161f26/mac)).
- **LibreOffice:** free and open source (MPL 2.0). Converts Office documents to and from DOCX, PDF and other formats. Version 26.8 adds Markdown import and export. Apple silicon and Intel builds.
- **calibre:** converts ebooks between dozens of file types. Free and open source (GPL v3). Needs macOS 14 or later.

Related: [convert a PDF to Word](https://yummyorange.com/blog/pdf-to-word-on-mac) and [turn an EPUB into a PDF](https://yummyorange.com/blog/epub-to-pdf-on-mac).

## One app for every file type

If your files are a mix, one app that handles all of them is easier than learning five. YummyOrange is ours: free, open source (MIT) and about 7 MB.

- Drag files, press ⇧ Shift, let go on a format. A new file appears beside the original.
- Converts images (RAW too), video, audio, PDFs and documents, many at once.
- Everything runs on your Mac. Nothing is uploaded.
- Needs macOS 13 Ventura or later on Apple silicon.
- No presets. If you want to fine-tune video settings, HandBrake suits that better.

![A spreadsheet is dragged on a Mac and a wheel of formats opens under the pointer, which rests on PDF with ODS, CSV and TSV around it.](app-demo.gif)

*A spreadsheet over the Convert wheel, about to become a PDF.*

[Download the free app](https://yummyorange.com/#download) or [read its code on GitHub](https://github.com/furqan4545/yummyorange).

- **Other drag-and-drop options:** OpenShelf and Filee also convert with a drag and a key, and their sites say they're open source.
- **Media only:** Shutter Encoder handles video, audio and images in one window, but not documents.
- **Leaving Permute, a paid app?** See [free Permute alternatives](https://yummyorange.com/blog/permute-alternative).

## Online converters: no install, but they upload your file

An online converter sends your file to its server, converts it there and sends it back.

- **CloudConvert free tier:** 10 conversions a day, files up to 1 GB, 5 minutes of processing ([CloudConvert pricing](https://cloudconvert.com/pricing)).
- **Its privacy promise:** files stay only while processing and are deleted right after. Its parent company has been ISO 27001 certified since January 2024 ([CloudConvert security](https://cloudconvert.com/security)).
- **Big videos:** the whole file has to upload before conversion starts.
- **Our advice:** fine for a public PDF. Keep contracts, IDs and medical files on your Mac.

![Meme of a koala asleep in the fork of a tree, captioned: Uploading a 2 GB video to a free online converter. Still at 4%.](meme-koala-upload.jpg)

*Base photo: [“Sleeping Koala (6730983867)”](https://commons.wikimedia.org/wiki/File:Sleeping_Koala_(6730983867).jpg) by Alex Proimos from Sydney, Australia, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

## What to check before you install

<!-- UNIQUE INSIGHT: Applies Apple's Rosetta end date (Apple Support 102527, 2026-09-21) to free converters: Adapter, a free converter with its own ranking product page, is listed as Intel-only by one tracker (doesitarm), so it may stop running on Apple silicon Macs from macOS 28. Adapter's status and release date are single-source and labelled as such. -->

### Intel-only apps are running out of time

Apple says Rosetta, which lets Apple silicon Macs run Intel apps, is available through macOS 27. From macOS 28 it covers only some older games ([Apple](https://support.apple.com/en-us/102527)).

- **Adapter:** a free video, audio and image converter. One tracker lists it as Intel-only ([doesitarm](https://doesitarm.com/app/adapter)). A 3.0 beta exists ([Macroplant](https://macroplant.com/adapter)).
- **If you rely on an Intel-only converter:** plan a replacement before you move to macOS 28.
- **Check any app:** select it in Applications, choose File > Get Info and read Kind. "Application (Intel)" means it needs Rosetta.

### Blocked downloads

Since macOS Catalina, Gatekeeper by default expects apps from outside the App Store to be notarized by Apple. If macOS blocks one, go to System Settings > Privacy & Security and click Open Anyway. Do that only for apps you trust, downloaded from the developer's own site ([Apple](https://support.apple.com/en-us/102445)).

### Copy-protected files

calibre can't open DRM-protected EPUBs ([calibre FAQ](https://manual.calibre-ebook.com/faq.html)). In the US, breaking DRM falls under the anti-circumvention rules of DMCA Section 1201 ([US Copyright Office](https://www.copyright.gov/1201/)). This isn't legal advice.

## Which free converter fits your setup?

- **Intel Mac:** HandBrake, VLC, XnConvert and LibreOffice run on Intel. Shutter Encoder and YummyOrange need Apple silicon.
- **Older macOS:** calibre now needs macOS 14 Sonoma. HandBrake supports macOS 10.13 and later, VLC 10.7.5 and later.
- **Work Mac that blocks installs:** stick to Finder, Preview and Pages. Use CloudConvert only for files you're allowed to upload.
- **Converting for a business:** XnConvert needs a company licence, from EUR 15. FFmpeg's site warns that commercial products may owe patent fees ([FFmpeg legal](https://ffmpeg.org/legal.html)).

## FAQ

### Does a Mac have a built-in file converter?

Yes, for common jobs. Finder's Convert Image and Preview's Export handle pictures, Encode Selected Video Files handles video, and Pages exports documents. Shortcuts can run repeat jobs.

### Do free file converters upload my files?

Online ones do: your file goes to their server. Every desktop app on this page converts on your Mac.

### Which free converters are open source?

HandBrake, VLC, LibreOffice, calibre, FFmpeg and YummyOrange. Shutter Encoder publishes its source on GitHub. OpenShelf and Filee say they're open source too.

## The bottom line

Start with Finder, Preview and Pages, and install an app only when a file beats them. Converted a video that's still too big to send? See how to [email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac).

*Cover photo: [“Apple iPhone 13 Pro on MacBook Pro 05”](https://commons.wikimedia.org/wiki/File:Apple_iPhone_13_Pro_on_MacBook_Pro_05.jpg) by SimonWaldherr, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
