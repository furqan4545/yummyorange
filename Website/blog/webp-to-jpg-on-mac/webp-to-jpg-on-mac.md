---
title: "How to Convert WebP to JPG on a Mac: 4 Free Ways (2026)"
description: "Convert WebP to JPG on a Mac with no upload: Finder's Convert Image, Preview, Terminal or a free drag-and-drop app. Steps, batch tips and what JPG drops."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/webp-to-jpg-on-mac"
slug: "webp-to-jpg-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A silver 2024 iMac on a desk, the kind of Mac you can use to convert WebP images to JPG."
tags: ["webp", "jpg", "mac", "macos", "image conversion"]
lastUpdated: "2026-12-05"
---

Saved a picture from a website and got a `.webp` file? Your Mac can turn it into a JPG without uploading it anywhere.

**Fastest way:** in Finder, Control-click the WebP and choose **Quick Actions > Convert Image**, then pick JPEG. The JPG appears next to the original.

Converting iPhone photos instead? See [HEIC to JPG on a Mac](https://yummyorange.com/blog/heic-to-jpg-on-mac).

![A white cockatoo looks sideways in suspicion, captioned 'Right-click, save image as' and 'Why is it .webp?'.](meme-cockatoo-webp.jpg)

*Base photo: [“Cacatua alba -upper body-8a”](https://commons.wikimedia.org/wiki/File:Cacatua_alba_-upper_body-8a.jpg) by thechosenrebel, [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0), via Wikimedia Commons; caption added; shared under the same licence.*

> **Key Takeaways**
> - Finder's Convert Image Quick Action is the quickest built-in way (macOS Monterey 12 or later). It converts many files at once.
> - Preview adds what Convert Image lacks: a JPEG Quality slider.
> - JPG can't keep transparency or animation. Keep logos and cutouts as PNG.
> - Don't be surprised if the JPG is bigger than the WebP. WebP compresses better.
> - Every method here runs on your Mac. Nothing gets uploaded.

## Which method should you use?

<!-- UNIQUE INSIGHT: One place for the macOS version each method needs (Big Sur 11 for WebP via Safari 14, Monterey 12 for Convert Image, Ventura 13 for the app), sourced from Apple and MacRumors. None of the pages ranking for this query lists them together (research packet, Dec 2026). -->

| Method | Best for | Quality setting | Needs |
|---|---|---|---|
| Finder Quick Action | Speed, one file or a batch | None, size presets only | macOS Monterey 12+ |
| Preview | Picking the quality | Slider | macOS Big Sur 11+ (see note) |
| Terminal (`sips`) | Whole folders | `low` to `best`, or a % | A little Terminal comfort |
| Free drag-and-drop app | Many formats, one gesture | Fixed at 85% | macOS Ventura 13+, Apple silicon |

- All four can convert a batch.
- Not sure which macOS you have? Apple menu > About This Mac.
- Note: Apple doesn't say when Preview learned WebP. Safari 14 added WebP support and shipped with macOS Big Sur 11 ([Apple](https://developer.apple.com/documentation/safari-release-notes/safari-14-release-notes)), so treat Big Sur as the minimum.

## Method 1: Finder Quick Action (fastest)

The Convert Image Quick Action arrived in macOS Monterey 12 ([MacRumors](https://www.macrumors.com/how-to/convert-images-macos-finder/)).

1. In Finder, select one or more WebP files.
2. Control-click (or right-click) and choose **Quick Actions > Convert Image** ([Apple](https://support.apple.com/guide/mac-help/perform-quick-actions-in-the-finder-on-mac-mchl97ff9142/mac)).
3. Set Format to **JPEG**.
4. Set Image Size to **Actual Size**.
5. Click the Convert button.

The JPG saves beside the original, and the WebP stays untouched.

- No quality slider here. Need one? Use Preview.
- Small, Medium and Large are preset sizes. Actual Size keeps every pixel. Shrinking on purpose? See [resize images on a Mac](https://yummyorange.com/blog/resize-images-on-mac).
- The Preserve Metadata box controls whether the original's metadata comes along.

## Method 2: Preview (choose the quality)

1. Control-click the WebP and choose **Open With > Preview**.
2. Choose **File > Export**.
3. Set Format to **JPEG**.
4. Drag the Quality slider. Closer to Best means sharper and bigger.
5. Click **Save**.

- Many files: open them in one Preview window, select them all in the sidebar, choose **File > Export Selected Images** and pick JPEG ([Apple's Preview guide](https://support.apple.com/guide/preview/convert-image-file-types-prvw1012/mac)).
- Format missing from the list? Option-click the Format menu to see more.

## Method 3: Terminal (whole folders)

`sips` is an image tool built into macOS. Open Terminal (Applications > Utilities).

Convert one file:

```bash
sips -s format jpeg photo.webp --out photo.jpg
```

Set the quality (`low`, `normal`, `high`, `best`, or a percentage):

```bash
sips -s format jpeg -s formatOptions high photo.webp --out photo.jpg
```

Convert every WebP in a folder. First type `cd ` (with a space), drag the folder onto the Terminal window and press Return. Then run:

```bash
for f in *.webp; do sips -s format jpeg -s formatOptions 85 "$f" --out "${f%.webp}.jpg"; done
```

- New JPGs land next to the originals. The WebPs stay.
- Same limits as any JPG: no transparency, one frame.
- Run `man sips` to see every option.

## Method 4: Drag and drop with a free app

[YummyOrange](https://yummyorange.com/#download) is a free, open-source (MIT) menu-bar app for macOS 13 Ventura or later on Apple silicon, about 7 MB. Full disclosure: we make it.

1. Open the app from the menu bar.
2. Select your WebPs, start dragging and press **⇧ Shift**.
3. Let go on **JPG**. A `name.jpg` appears beside each one.

![A wheel of format choices opens under a WebP image being dragged on a Mac, with the pointer on JPG and PNG, HEIC, TIFF, AVIF, GIF, BMP, PDF and PPTX around it.](app-demo.gif)

- 85% quality, same size in pixels.
- See-through areas turn white, and an animated WebP gives its first frame. Want to keep either? Let go on PNG instead.
- Camera and location details stay. Sharing publicly? [Remove location and metadata](https://yummyorange.com/blog/remove-metadata-on-mac) first.
- Too big? Drag the JPG, press ⌘ Command, let go on Compress to… and type a size in MB.
- Runs on your Mac. No uploads, and there's no server.

## What JPG can't keep

| | WebP | JPG | PNG |
|---|---|---|---|
| See-through areas | Yes | No | Yes |
| Animation | Yes | No | Only as APNG |
| Compression | Lossy or lossless | Lossy | Lossless |

Sources: [Google](https://developers.google.com/speed/webp), [MDN](https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Formats/Image_types).

**Transparency gets filled in.** JPEG has no alpha channel, and MDN calls PNG "the fallback for any image needing transparency." Keep logos and cutouts as PNG.

![A logo with a see-through background as a WebP sits cleanly on a dark page, while the same logo as a JPG sits inside a white box.](webp-vs-jpg-transparency.png)

*Same logo, same dark page: the WebP keeps its see-through background, the JPG gets a white box. Diagram by YummyOrange.*

**Animation stops.** A JPG holds one still frame. To keep the motion, convert to GIF or PNG with the app in Method 4.

**The file often gets bigger.** Google says lossy WebP files are 25-34% smaller than comparable JPEGs at the same measured quality ([Google](https://developers.google.com/speed/webp)). Need a smaller JPG? Lower Preview's Quality slider or [compress the file](https://yummyorange.com/blog/compress-files-on-mac).

**Quality can drop with each save.** JPEG is lossy. Convert once, straight from the WebP, at Actual Size or high quality. Don't keep editing and re-saving the JPG.

## Stay safe

- **Private image? Skip online converters.** They upload your file to someone else's server. All four methods here stay on your Mac.
- **Keep macOS and your browser updated.** Image files can carry attacks. In September 2023, Google said an exploit for a bug in libwebp, the WebP code library (CVE-2023-4863), existed in the wild ([CERT-EU](https://www.cert.europa.eu/publications/security-advisories/2023-063/)). That same month, Apple patched an ImageIO flaw (CVE-2023-41064) that let a malicious image run code, and said it "may have been actively exploited" ([Apple](https://support.apple.com/en-us/HT213906)).
- **A new format doesn't make an image yours.** In the U.S., copyright protection starts once a work is fixed in a tangible form, with no registration needed ([U.S. Copyright Office](https://www.copyright.gov/help/faq/faq-general.html)). This isn't legal advice.

## Quick questions

### Why do websites use WebP?

Smaller files. Google built WebP for the web, and it handles lossy, lossless, transparency and animation in one format ([Google](https://developers.google.com/speed/webp)).

### Why don't I see Convert Image in Quick Actions?

It needs macOS Monterey 12 or later. On Big Sur, use Preview or Terminal.

### Can I open a WebP without converting it?

Yes. On macOS Big Sur 11 or later, Safari and Preview open WebP files. Convert only when an app, site or person needs a JPG.

### Can I turn a JPG back into WebP?

Not with Convert Image: it only makes JPEG, PNG and HEIF. In the app from Method 4, drag the JPG, press ⇧ Shift and let go on WebP.

## Next steps

Use Quick Action for speed, Preview for quality, Terminal for folders and the app for drag and drop.

- [Convert any file on your Mac](https://yummyorange.com/blog/convert-files-on-mac)
- [The best free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac)
- [Combine images into one PDF](https://yummyorange.com/blog/jpg-to-pdf-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
