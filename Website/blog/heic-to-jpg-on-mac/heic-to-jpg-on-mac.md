---
title: "How to Convert HEIC to JPG on Mac: 5 Free Ways (2026)"
description: "Convert HEIC to JPG on a Mac with Finder, Preview, Photos, Terminal or a free drag-and-drop app, plus the iPhone setting that stops new HEIC photos."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/heic-to-jpg-on-mac"
slug: "heic-to-jpg-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An iPhone lying on a wooden desk beside an Apple Watch, an Apple Pencil, a clip-on phone lens and a camera."
tags: ["HEIC", "JPG", "Mac", "iPhone photos", "image conversion"]
lastUpdated: "2026-12-05"
---

Your Mac can turn HEIC into JPG with nothing to download. In Finder, **Control-click the photo, choose Quick Actions > Convert Image and set Format to JPEG**. It works on one photo or a whole selection ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/mchl97ff9142/mac)).

Preview adds a quality slider, Terminal handles whole folders, and one iPhone setting stops new HEIC photos at the source. Converting other file types? See [how to convert files on a Mac](https://yummyorange.com/blog/convert-files-on-mac).

> **Key Takeaways**
> - **Fastest:** in Finder, Control-click the HEIC photo, choose Quick Actions > Convert Image, pick JPEG (macOS Monterey or later).
> - **Quality control:** Preview or Photos, through File > Export, set to JPEG.
> - **Whole folders:** one `sips` command in Terminal.
> - **No more HEIC:** iPhone Settings > Camera > Formats > Most Compatible (new photos only).
> - **Expect bigger files:** Apple says HEIC averages about half the size of JPEG at the same visual quality.

## Which method should you use?

Finder is fastest, Preview gives you quality control, and Terminal chews through folders. All five handle batches, and all five do the conversion on your Mac.

| Method | Best for | Quality setting | Needs |
|---|---|---|---|
| Finder Quick Action | Speed, one or many photos | None (size only) | macOS Monterey or later |
| Preview | Choosing the quality | Quality slider | Built in |
| Photos | Photos already in your library | JPEG Quality setting | Built in |
| Drag-and-drop app | One gesture from anywhere | Fixed at 85% | macOS 13 or later, Apple silicon |
| Terminal (`sips`) | Whole folders | low, normal, high, best or a percentage | Built in |

## Method 1: Finder Quick Action (fastest)

Finder's built-in Convert Image action makes a JPG copy of any HEIC photo. It needs macOS Monterey or later ([MacRumors](https://www.macrumors.com/how-to/convert-images-macos-finder/)).

1. Select one or more HEIC photos in Finder.
2. Control-click (or right-click) and choose **Quick Actions > Convert Image**. Some macOS versions tuck it under Quick Actions > More.
3. Set Format to JPEG and Image Size to Actual Size.
4. Tick Preserve Metadata to keep details such as date and location.
5. Confirm the conversion.

**Check:** a `.jpeg` copy appears next to each original, and the HEIC stays untouched ([Popular Science](https://www.popsci.com/diy/convert-heic-images-mac/)). `.jpeg` and `.jpg` are the same format.

- No quality slider here. Use Preview if file size matters.
- Small, Medium and Large shrink the photo. For exact pixel sizes, see [how to resize images on a Mac](https://yummyorange.com/blog/resize-images-on-mac).

## Method 2: Preview (choose the quality)

Preview's JPEG export has a Quality slider, so you decide the trade-off between file size and detail ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw1012/mac)).

1. Open the HEIC photo in Preview.
2. Choose **File > Export**.
3. Set Format to JPEG and drag Quality toward Best.
4. Click Save.

**Check:** the JPG lands where you saved it, and the HEIC stays as it was.

- Many photos: open them in one Preview window, select them all in the sidebar, then export.

## Method 3: Photos (photos already in your library)

Photos exports JPEGs straight from your library, so you don't have to drag files out first ([Apple Photos User Guide](https://support.apple.com/en-am/guide/photos/pht6e157c5f/mac)).

1. Select the photos.
2. Choose **File > Export > Export 12 Photos** (the number matches your selection).
3. Set Photo Kind to JPEG, then pick JPEG Quality and Size.
4. Click Export and choose a folder.

**Check:** the JPGs appear in that folder, and your library doesn't change.

- Skip Export Unmodified Original. It keeps the HEIC format.

## Method 4: Drag and drop with a free app

Drag the photos, press Shift, drop on JPG. That's the whole job in YummyOrange, a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Select the HEIC photos (one or many).
2. Start dragging them.
3. Press **⇧ Shift**. The Convert wheel opens under the pointer.
4. Let go on JPG.

**Check:** a JPG copy appears beside each original, and the HEIC is kept.

![A HEIC photo is dragged on a Mac, Shift opens a wheel of formats under the pointer, and dropping it on JPG creates a JPG copy beside the original.](app-demo.gif)

- JPGs save at 85% quality.
- Date, camera details and GPS location carry over. Sharing without them? Drag, press ⌘ Command, let go on Strip Metadata.
- Everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read its source on GitHub](https://github.com/furqan4545/yummyorange).

![A ring of format buttons sits open on a Mac desktop with the pointer on JPG, and PNG, WebP, TIFF, AVIF, GIF, BMP, PDF and PPTX arranged around it.](app-still.webp)

*The same Shift wheel also converts photos to PNG, WebP, TIFF, AVIF, GIF, BMP, PDF and PPTX.*

Comparing options? See the roundup of [free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac).

## Method 5: Terminal for whole folders

macOS includes `sips`, a command-line image tool that converts a folder in one line. For a single photo:

```bash
sips -s format jpeg IMG_0001.HEIC --out IMG_0001.jpg
```

For a whole folder, open Terminal, type `cd ` (with a space), drag the folder into the window and press Return. Then run:

```bash
for f in *.HEIC; do sips -s format jpeg -s formatOptions high "$f" --out "${f%.*}.jpg"; done
```

**Check:** run `ls *.jpg` to list the new files.

- Always include `--out`. Without it, sips changes the original file.
- `formatOptions` sets quality: low, normal, high, best or a percentage ([ss64 sips reference](https://ss64.com/mac/sips.html)).
- Files end in lowercase `.heic`? Change `*.HEIC` to `*.heic`.
- Apple's online docs don't cover HEIC in sips, so read `man sips` and test on copies first.

## Why do HEIC photos need converting?

HEIC files are small, but plenty of software still can't open them. iPhone 7 and later models have been able to shoot HEIC since iOS 11, and they do it when the camera format is set to High Efficiency ([Apple](https://support.apple.com/en-us/116944)).

![Meme of a statue burying its face in its hand, captioned with a Windows PC answering 40 iPhone vacation photos with 'You need an extension to use this file.'](meme-heic-windows-facepalm.jpg)

*Base photo: [“Paris Tuileries Garden Facepalm statue”](https://commons.wikimedia.org/wiki/File:Paris_Tuileries_Garden_Facepalm_statue.jpg) by Alex E. Proimos, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

- **About half the size:** Apple says HEVC compression averages 2x versus JPEG at the same visual quality ([WWDC17 session 513](https://developer.apple.com/videos/play/wwdc2017/513/)).
- **Windows 10:** Photos says "You need an extension to use this file." The fix takes HEIF Image Extensions (free) plus HEVC Video Extensions ($0.99), and Microsoft says you need both, even for photos only ([Microsoft Support](https://support.microsoft.com/en-au/windows/photos-app-video-editor-error-can-t-view-this-file-type-173ae0be-2b7d-d413-589e-84ccca0de02e)).
- **Web browsers:** only Safari 17 and later shows HEIC. Chrome, Edge and Firefox don't, and caniuse puts global support at 15.2% ([caniuse](https://caniuse.com/heif), November 2026 data).
- **Mac screenshots:** on supported Macs with macOS Tahoe 26 or later, screenshots save as HEIF when the Screenshot app's Capture Format is set to HDR ([Apple](https://support.apple.com/en-us/116944)).

| Feature | HEIC | JPG |
|---|---|---|
| File size, same photo | About half of JPEG, on average | Bigger |
| Windows 10 Photos | Needs two extensions | Opens |
| Web browsers | Safari 17 and later only | All major browsers |
| iPhone camera setting | High Efficiency | Most Compatible |

## How do you stop your iPhone saving HEIC?

Switch the camera to Most Compatible. New photos then save as JPEG, and new videos as H.264 ([Apple](https://support.apple.com/en-us/116944)).

1. Open **Settings > Camera > Formats**.
2. Tap Most Compatible.

- Photos you already took stay HEIC. Convert those with any method above.
- New photos take more space, since JPEG compresses less.
- To switch back, tap High Efficiency.

## Will converting lose quality or location data?

You lose a little quality, usually too little to see. Whether location data survives depends on the method.

- **Quality:** JPEG is lossy ([MDN](https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Formats/Image_types)), so convert from the HEIC original and keep quality high in Preview or Photos.
- **Zero loss:** export PNG or TIFF instead, and expect much bigger files.
- **Size:** the JPG usually comes out bigger than its HEIC.
- **Finder:** tick Preserve Metadata.
- **Drag-and-drop app:** keeps date, camera details and GPS.
- **Preview and Photos:** Apple's guides don't say what survives.
- **Check any JPG:** open it in Preview and choose **Tools > Show Location Info**. If it's greyed out, the file has no location data ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw19865/mac)).

Posting photos publicly? [Remove location data first](https://yummyorange.com/blog/remove-metadata-on-mac).

## FAQ

### Is HEIC the same as HEIF?

Nearly. HEIF is the image container standard (ISO/IEC 23008-12), and HEIC is a HEIF file whose pictures use HEVC compression ([Library of Congress](https://loc.gov/preservation/digital/formats/fdd/fdd000525.shtml)). HEIF files can carry Exif metadata, such as date and location.

### Will converting delete my HEIC photos?

No. Finder, Preview, Photos and the drag-and-drop app all write a new JPG and leave the HEIC alone. In Terminal, the original is safe only if you use `--out`.

### Do I need to convert before sharing from my iPhone?

Often not. Apple says AirDrop, Messages and email may send a JPEG when the receiving device can't handle HEIF. A USB import to a computer may convert too, unless Keep Originals is selected in Settings > Apps > Photos ([Apple](https://support.apple.com/en-us/116944)).

### Can I convert HEIC to PNG instead?

Yes. Finder's Convert Image, Preview and Photos all offer PNG. PNG keeps every pixel but makes much bigger files.

## The bottom line

Finder's Convert Image covers most jobs. Reach for Preview when quality matters, Terminal for folders, and Most Compatible to stop new HEIC photos at the source.

Related guides:

- [Convert WebP to JPG on a Mac](https://yummyorange.com/blog/webp-to-jpg-on-mac)
- [Turn JPGs into a PDF](https://yummyorange.com/blog/jpg-to-pdf-on-mac)
- [Make a photo collage on a Mac](https://yummyorange.com/blog/make-photo-collage-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
