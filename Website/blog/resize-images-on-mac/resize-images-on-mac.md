---
title: "How to Resize Images on a Mac: 7 Free Ways"
description: "Resize images on a Mac with Finder, Preview, Photos, Mail, Terminal or a free app, plus batch resizing, the Resample trap and how to drop location data."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/resize-images-on-mac"
slug: "resize-images-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An Apple Studio Display and a Mac Studio with their accessories, the kind of desktop Mac setup people use to resize photos."
tags: ["resize images", "Mac", "Preview", "Finder", "photos"]
lastUpdated: "2026-12-05"
---

The fastest way to resize images on a Mac is already in Finder. Select the photos, Control-click, choose **Quick Actions > Convert Image** and pick a size. Resized copies land next to the originals ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/mchl97ff9142/mac), [MacRumors](https://www.macrumors.com/how-to/convert-images-macos-finder/)).

Need an exact pixel width, a whole folder, or a copy without your location? Pick a method below. Changing the format as well? See [how to convert files on a Mac](https://yummyorange.com/blog/convert-files-on-mac).

> **Key Takeaways**
>
> - **Fastest:** Finder's Convert Image makes resized copies in a few clicks, in preset sizes only (macOS Monterey or later).
> - **Exact size:** Preview's Tools > Adjust Size. Keep **Resample image** ticked, or the pixel count never changes.
> - **Lots of files:** Preview's sidebar, one `sips` command, an Automator Quick Action or the drag-and-drop app.
> - **Privacy:** a resized copy can keep its GPS location. Untick Preserve Metadata in Convert Image to drop it.
> - **Size to aim for:** 1280 to 2000 px on the long edge suits email and screens (our starting point, not a rule).

## Which method should you use?

Pick by the job. All seven are free and run on your Mac.

| Method | Best for | Exact pixel size? | Your original |
|---|---|---|---|
| Finder Convert Image | Quick copies to share (macOS 12+) | No: Small, Medium, Large | Kept, you get a copy |
| Preview | One exact width or height | Yes | Changed, so duplicate first |
| Photos | Pictures in your Photos library | Pick from a Size menu | Kept, it exports copies |
| Mail | Photos you're emailing | No: a size pop-up | Kept |
| Drag-and-drop app | Exact sizes, many files (macOS 13+, Apple silicon) | Yes | Kept, you get a copy |
| Automator Quick Action | The same size, again and again | Yes, one fixed size | Kept, with Copy Finder Items |
| Terminal (`sips`) | Whole folders | Yes | Overwritten unless you add `--out` |

## Method 1: Finder Convert Image (fastest)

Convert Image is a Finder Quick Action that saves a resized copy beside each original. It needs macOS Monterey or later ([MacRumors](https://www.macrumors.com/how-to/convert-images-macos-finder/)).

1. Select one or more images in Finder.
2. Control-click and choose **Quick Actions > Convert Image**. If it isn't listed, look under Quick Actions > More.
3. Set Format to JPEG, PNG or HEIF.
4. Set Image Size to Small, Medium, Large or Actual Size.
5. Untick **Preserve Metadata** to drop location, camera and date details. Leave it ticked to keep them.
6. Confirm.

**Check:** a resized copy appears next to each original.

- From a 4032 x 3024 photo, Large gave 1280 px across, Medium 640 and Small 320 ([MacMost](https://macmost.com/using-the-new-convert-image-quick-action-on-a-mac.html), November 2021). A portrait photo came out 960 x 1280 at Large ([OWC](https://eshop.macsales.com/blog/78735-how-to-convert-an-image-with-quick-action-in-macos-monterey/)), so Large caps the long edge at 1280.
- No custom sizes and no quality setting.
- It won't enlarge an image that's already smaller than the preset ([MacMost](https://macmost.com/using-the-new-convert-image-quick-action-on-a-mac.html)).

![Bar chart of the long edge after Finder's Convert Image on a 4032 x 3024 photo: Actual Size 4032 pixels, Large 1280, Medium 640, Small 320.](convert-image-sizes.svg)

*Source: [MacMost](https://macmost.com/using-the-new-convert-image-quick-action-on-a-mac.html), November 2021. Large caps the long edge at 1280 px.*

## Method 2: Preview (any exact size)

Preview resizes to any width, height or percentage with **Tools > Adjust Size** ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw2015/mac)).

1. **Duplicate the image first:** select it in Finder and press ⌘ Command-D. Preview saves changes over the file you open ([MacMost](https://macmost.com/how-to-batch-process-images-with-mac-preview.html)).
2. Open the copy in Preview and choose **Tools > Adjust Size**.
3. Set the unit to pixels or percent, then type a Width. The Height follows.
4. Leave **Scale proportionally** and **Resample image** ticked.
5. Click OK.

**Check:** select the file in Finder and press ⌘ Command-I. Dimensions, under More Info, shows the new size.

- **Fit into** offers ready-made sizes.
- Adjust Size has no quality setting. For a lighter JPEG, choose **File > Export** and move the Quality slider ([MacMost](https://macmost.com/crop-resize-and-export-an-image-with-preview.html)).

### Resize a batch in Preview

1. Duplicate the photos, or copy them into a new folder.
2. Select the copies in Finder and open them together, so they share one Preview window.
3. Click a thumbnail in the sidebar, then press ⌘ Command-A to select them all.
4. Choose **Tools > Adjust Size**, set the size and click OK ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw2015/mac)).

**Check:** Get Info on any copy shows the new dimensions.

## Method 3: Photos (pictures in your library)

Photos exports resized copies straight from your library ([Apple Photos User Guide](https://support.apple.com/guide/photos/pht6e157c5f/mac)).

1. Select the photos.
2. Choose **File > Export > Export 3 Photos** (the number matches your selection).
3. Set Photo Kind to JPEG, then click the arrow beside it to show JPEG Quality and Size.
4. Pick a Size, click Export and choose a folder.

**Check:** the resized copies appear in that folder.

## Method 4: Mail (while you email)

Mail can shrink photos as you attach them. Apple says a size pop-up appears on the right side of the message header "if different sizes are available" ([Apple Mail User Guide](https://support.apple.com/guide/mail/mlhlp1050/mac)).

1. Attach the photos to a new message.
2. Open the size pop-up on the right of the message header.
3. Choose a smaller size, then send.

## Method 5: Drag and drop with a free app

YummyOrange, a free, open-source (MIT) Mac app, resizes pictures by width, height, long edge or percentage straight from a drag. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Select one picture or many, and start dragging.
2. Press **⌘ Command**. The Tools wheel opens under the pointer.
3. Let go on **Resize…**.
4. In **Resize by**, choose Percentage, Width, Height or Long edge.
5. Type the **Size** and click **Resize**.

**Check:** copies named "*name* resized" appear beside the originals, in the same format.

![A wheel of image tools opens under a photo being dragged on a Mac, with the pointer resting on Resize and the other image tools around it.](app-demo.gif)

- **Proportions stay:** set one side or a percentage, and the other side follows.
- **No accidental upscaling:** it enlarges only with Allow enlarging ticked, which is off at first. SVG drawings are redrawn sharp at any size, as PNG.
- **Animated GIFs keep moving:** every frame of an animated GIF or PNG is resized.
- **Metadata stays:** date, camera details and location carry over. For a clean copy, drag again, press ⌘ and let go on Strip Metadata.
- **Quick options:** Half Size halves both sides in one go. Compress to… aims at a size in MB instead.
- Everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 6: Automator Quick Action (your size, one click)

An Automator Quick Action puts your own fixed size, such as 1200 px, in Finder's Quick Actions menu ([MacRumors](https://www.macrumors.com/how-to/save-time-resizing-images-on-mac-quick-action)).

1. Open Automator, choose **File > New** and pick **Quick Action**.
2. Set **Workflow receives current** to image files in Finder.
3. Drag **Scale Images** from the Photos section of the library into the workflow.
4. When Automator offers to add **Copy Finder Items**, click Add and pick where the copies go. Your originals stay untouched.
5. Type a size, such as 1200 pixels, and save with a name like "Resize to 1200".

**Check:** Control-click a photo. "Resize to 1200" now sits under Quick Actions.

- Shortcuts can do this too: Apple lists resizing among its image actions ([Apple Shortcuts User Guide](https://support.apple.com/guide/shortcuts-mac/apdad3cbabfc/mac)).

## Method 7: Terminal for whole folders

`sips`, an image tool built into macOS, resizes a whole folder with one command.

1. Open Terminal, type `cd ` (with a space), drag the folder into the window and press Return.
2. Paste these two lines and press Return:

```bash
mkdir resized
sips -Z 1200 *.jpg --out resized
```

**Check:** `open resized` shows the copies in Finder.

- `-Z 1200` fits the longest side into 1200 px and keeps the proportions.
- For one file: `sips -Z 1200 photo.jpg --out photo-1200.jpg`.
- **Always add `--out`.** Without it, sips overwrites the original.
- Files end in `.JPG` or `.jpeg`? Change `*.jpg` to match.
- Apple's online guides don't cover these options, so check `man sips` and test on copies first.

## Common mistakes

<!-- UNIQUE INSIGHT: Apple's Adjust Size help tells readers to deselect Resample to shrink "without losing any detail", but that only changes DPI; Apple's own reduce-file-size steps say to select it. None of the five top-ranking guides reviewed in research explain this. -->

- **Turning off Resample image.** Apple's Adjust Size help says to deselect it to make an image smaller "without losing any detail" ([Apple](https://support.apple.com/guide/preview/prvw2015/mac)). With it off, Preview only changes the print size (DPI), and the pixel count stays the same ([MacMost](https://macmost.com/crop-resize-and-export-an-image-with-preview.html)). Apple's own steps for cutting file size tell you to select it. **Keep it on** for email and the web.
- **Unticking Scale proportionally.** Change one side and the photo stretches. Keep it ticked.
- **Resizing your only copy.** Preview saves over the original, and `sips` without `--out` overwrites it. Duplicate first.
- **Blowing up a small photo.** Enlarging can't add detail the camera never caught, and Convert Image won't even try. Start from the biggest original you have.

![A long, low dachshund seen from the side, captioned 'Unticked Scale proportionally' and 'Now every photo looks like this'.](meme-dachshund-scale.jpg)

*Base photo: [“Dachshund rabbit”](https://commons.wikimedia.org/wiki/File:Dachshund_rabbit.JPG) by Томасина, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0), via Wikimedia Commons; caption added; shared under the same licence.*

## What size should you resize to?

Size the picture for where it's going. iPhone photos start big: on supported models, the Main and Fusion cameras shoot 24 MP by default, with 48 MP optional ([Apple iPhone User Guide](https://support.apple.com/guide/iphone/change-advanced-camera-settings-iphb362b394e/ios)).

| Where it's going | Starting point | Why |
|---|---|---|
| Email or chat | 1280 to 2000 px on the long edge | Gmail caps attachments at 25 MB; in Gmail, bigger files go as a Drive link ([Google](https://support.google.com/mail/answer/6584?hl=en)) |
| A website or blog | The width it's shown at | Desktop-sized images can use 2 to 4x more data than needed on phones ([web.dev](https://web.dev/articles/serve-responsive-images)) |
| Print | Keep every pixel | Change the print size with Resample off instead |

These starting points are our recommendation, not a standard. For scale, one photo cut from 2976 to 2000 px wide shrank from 846 KB to 495 KB ([Hands-On Mac #159, TWiT](https://twit.tv/posts/transcripts/hands-mac-159-transcript), November 2024).

## Remove location before you share

A resized copy can still carry the photo's GPS location. Apple warns that people who get a shared photo "may be able to access the location metadata" ([Apple Personal Safety User Guide](https://support.apple.com/guide/personal-safety/manage-location-metadata-in-photos-ips0d7a5df82/web)).

- **Finder Convert Image:** untick Preserve Metadata. The copy drops GPS, camera and date details ([MacMost](https://macmost.com/using-the-new-convert-image-quick-action-on-a-mac.html), [OWC](https://eshop.macsales.com/blog/78735-how-to-convert-an-image-with-quick-action-in-macos-monterey/)).
- **Photos:** choose **Image > Location > Hide Location** ([Apple](https://support.apple.com/guide/personal-safety/manage-location-metadata-in-photos-ips0d7a5df82/web)).
- **The drag-and-drop app:** keeps location by default. Use Strip Metadata for a clean copy.

Full walkthrough: [remove location and metadata on a Mac](https://yummyorange.com/blog/remove-metadata-on-mac).

## FAQ

### How do I resize a photo without losing quality?

Shrink rather than enlarge, and keep Resample image ticked in Preview. Adjust Size has no quality control, so if you export a JPEG afterwards, keep Preview's Quality slider high ([MacMost](https://macmost.com/crop-resize-and-export-an-image-with-preview.html)).

### Can I resize HEIC photos?

Yes. Macs handle HEIF/HEIC on macOS High Sierra 10.13 and later ([Apple](https://support.apple.com/en-us/116944)). Convert Image can resize and switch to JPEG in one step, which helps when the person you're sending to can't open HEIC. Apple notes that AirDrop, Messages and email may convert to JPEG on their own when the receiving device can't read HEIF. To change only the format, see [convert HEIC photos to JPG on a Mac](https://yummyorange.com/blog/heic-to-jpg-on-mac).

### How do I make an image smaller in MB, not pixels?

Lower the JPEG quality: in Preview, choose File > Export and move the Quality slider down. Fewer pixels also means a smaller file, as the 2976 to 2000 px example above shows. The drag-and-drop app's Compress to… aims at a size in MB directly. More ways: [compress files on a Mac](https://yummyorange.com/blog/compress-files-on-mac).

## The short version

Work on copies, keep Resample ticked and size for where the picture is going.

- [Make a photo collage on a Mac](https://yummyorange.com/blog/make-photo-collage-on-mac)
- [Combine images into one PDF](https://yummyorange.com/blog/jpg-to-pdf-on-mac)
- [Convert WebP to JPG on a Mac](https://yummyorange.com/blog/webp-to-jpg-on-mac)

*Written by the team behind the drag-and-drop app in Method 5. Steps follow Apple's current Mac, Preview, Photos and Mail user guides, checked December 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
