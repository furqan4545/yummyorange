---
title: "How to Read a QR Code From an Image on a Mac: 5 Ways"
description: "Read a QR code from a screenshot or photo on a Mac: use your iPhone, Safari, Chrome Lens or a free offline app, then check the link before you open it."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/read-qr-code-from-image-on-mac"
slug: "read-qr-code-from-image-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A giant QR code on a billboard in Shibuya, Tokyo, partly hidden behind trees."
tags: ["QR code", "Mac", "screenshots", "Safari", "privacy"]
lastUpdated: "2026-12-05"
---

To read a QR code from an image on a Mac, **point your iPhone camera at the screen**, or drag the image onto a free QR reader app that copies the link for you. If the code is on a web page, Control-click it in Safari or use Google Lens in Chrome. Apple's guides don't say Preview or Photos can read one.

Need the words in an image rather than a code? See [how to copy text from a scanned PDF](https://yummyorange.com/blog/copy-text-from-scanned-pdf-on-mac).

> **Key Takeaways**
>
> - **Nothing to install:** point an iPhone or iPad camera at the code on your Mac screen. The link opens on the phone.
> - **Link on your Mac, offline:** in a free drag-and-drop app, drag the screenshot or photo, press ⌘ Command and let go on Read QR Code. It copies the link and doesn't open it.
> - **Code on a web page:** Control-click it in Safari, or right-click and choose Search with Google Lens in Chrome. Lens sends a screenshot of the page to Google.
> - **Before you open any link:** check it for misspellings and swapped letters, as the FTC advises.
> - **Won't scan?** Capture it again with a white margin on every side.

## Which method should you use?

Pick by where the code is, and by whether the image may leave your Mac.

| Method | Best for | Image leaves your Mac? | Needs a second device? |
|---|---|---|---|
| iPhone or iPad camera | Any code on your screen | No file is sent | Yes |
| Free drag-and-drop app | Screenshots and photos | No | No |
| Safari | Images on web pages | Not documented | No |
| Chrome with Google Lens | Images on web pages | Yes, a page screenshot goes to Google | No |
| Online decoder | Any image file | Yes, to the site's server | No |

## Code on your screen? Capture it first

Skip this if the code is already in a saved image or on a web page. Otherwise, screenshot just the code ([Apple](https://support.apple.com/en-us/102646)):

1. Press **Shift-Command-4**.
2. Drag a box around the code, **leaving a white margin on every side**.
3. Let go. The screenshot saves as a file, on the desktop by default.

- **Copy instead of save:** press Control-Shift-Command-4. The drag-and-drop app in Method 2 needs the saved file.
- **More options:** Shift-Command-5 opens the Screenshot app.

## Can Preview or Photos read a QR code?

Apple doesn't say they can, and other guides disagree.

<!-- UNIQUE INSIGHT: Apple's own Preview Live Text page and VisionKit note, set against conflicting third-party claims. None of the five pages that rank for this task settles the Preview question with Apple sources (research packet, section 4). -->

- **Apple's Preview guide**, which covers macOS 27 Golden Gate, says Live Text works with text, phone numbers, email addresses and web addresses in an image. It never mentions QR codes, and it notes Live Text isn't available in all regions or languages ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw625a5b2c/mac)).
- **Apple's developer docs** say the toolkit that gives apps Live Text ignores its QR and barcode option on macOS ([Apple VisionKit](https://developer.apple.com/documentation/visionkit/imageanalyzer/analysistypes/machinereadablecode)). That note covers apps built on the toolkit, so it may not describe Preview itself.
- **Photos:** no Apple source says either way.
- **Other guides split:** [FreeQR](https://freeqr.com/blog/scan-qr-code-from-picture) says Preview and Quick Look read QR codes. [MacPaw](https://macpaw.com/how-to/scan-qr-code-on-macbook) and [ScreenSnap](https://www.screensnap.pro/blog/scan-qr-code-from-picture) say macOS can't.
- **Quick test:** open the image in Preview and hover over the code. If Preview offers the link, you're done. If not, use a method below.

![A calico cat lies on a blanket and stares, unimpressed, captioned 'The QR code is already on my Mac' and 'Everyone: just point your phone at it'.](meme-cat-qr.jpg)

*Base photo: [“Calico cat with emerald eyes looking at the camera”](https://commons.wikimedia.org/wiki/File:Calico_cat_with_emerald_eyes_looking_at_the_camera.jpg) by Digitalmediajen, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0), via Wikimedia Commons; caption added; shared under the same licence.*

## Method 1: Point your iPhone or iPad at the screen

Nothing to install. Your phone's camera reads the code straight off the Mac's display ([Apple](https://support.apple.com/en-us/102680)).

1. Open the image on your Mac and zoom in so the code is large.
2. On the iPhone or iPad, open **Camera** and point it at the code, or open Control Center and tap **Scan Code**.
3. Open the link on the phone.

- The link opens on the phone, not on your Mac.
- No phone nearby, or want the link on the Mac? Use Method 2.

## Method 2: Drag the image onto a free app (screenshots and photos)

Drag the image, press ⌘ Command, let go on Read QR Code. That's the whole job in YummyOrange, a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Find the screenshot or photo (PNG, JPG, HEIC or WebP).
2. Start dragging it, then press **⌘ Command**. The Tools wheel opens under the pointer.
3. Let go on **Read QR Code**.
4. Paste the text anywhere.

**Check:** a note shows the first code. The text is on your clipboard, and a copy sits beside the image as "name codes.txt".

![A screenshot is being dragged on a Mac with the Tools wheel open under the pointer, which rests on Read QR Code, and Compress, Resize, Crop and Extract Text arranged around it.](app-demo.gif)

- **It doesn't open the link.** It only copies it, so you can check where it goes first.
- **Batches:** drag several images at once. Several codes in one picture come out in reading order.
- **Not just QR:** it also reads Aztec, Data Matrix, PDF417 and product barcodes (EAN, UPC, Code 128).
- **Offline:** everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 3: Control-click the image in Safari (web pages)

Safari can find a QR code in a web page image through its Control-click menu. WebKit, the engine behind Safari, marked QR code detection for the macOS context menu as fixed on February 27, 2023 ([WebKit Bugzilla](https://bugs.webkit.org/show_bug.cgi?id=252971)). That bug report is the only primary source for the feature.

1. Control-click (or right-click) the QR code image.
2. Choose the item that opens the code's link. Guides word it differently, for example "Open Link".

- **Saved image?** Dragging the file into a Safari window might work, but no source confirms it.

## Method 4: Google Lens in Chrome (web pages)

Chrome can send any image on a web page to Google Lens ([Chrome Help](https://support.google.com/chrome/answer/15086890?hl=en)).

1. Right-click the QR code image.
2. Choose **Search with Google Lens**.
3. Look for the code's link in the Lens results.

- **Privacy:** Lens sends Google a screenshot of the page plus page data. Google says it keeps them only briefly and doesn't use them for training.

## Method 5: An online QR decoder (last resort)

Upload the image and the site decodes it, but your image ends up on someone else's server.

- **Our advice:** don't upload tickets, boarding passes, or payment and login codes. Use Method 1 or 2 instead.
- **Uploading a photo anyway?** [Remove its location data first](https://yummyorange.com/blog/remove-metadata-on-mac).
- **Site won't take an iPhone photo?** [Convert the HEIC to JPG](https://yummyorange.com/blog/heic-to-jpg-on-mac) and try again.

## Check the link before you open it

A QR code can point anywhere, so read the address before you visit it.

- **Spelling:** look for misspellings and swapped letters ([FTC](https://www.consumer.ftc.gov/consumer-alerts/2026/09/see-qr-code-parked-somewhere-dont-scan-ityet), September 2026).
- **Right site:** make sure the address matches the site you expect, and be careful typing in logins or payment details ([FBI IC3](https://www.ic3.gov/PSA/2022/PSA220118), January 2022).
- **Your devices:** keep them updated and turn on multi-factor sign-in, the FTC adds.
- **Scanner apps:** the same FBI notice warns against installing third-party QR scanner apps on phones, since they can carry malware. Our advice: on any device, install a scanner only from a source you trust.

## QR code won't read? Try these fixes

- **Cropped too tight:** capture it again with a margin. A QR code needs a blank border four squares wide on every side, called the quiet zone, and cropping into it can break a scan ([QRcode.com](https://www.qrcode.com/en/howto/code.html)).
- **Too small or blurry:** zoom in, then capture again. The largest QR codes pack a 177 x 177 grid of squares ([QRcode.com](https://www.qrcode.com/en/codes/model12.html)), so every square needs to stay sharp.
- **Partly covered or scratched:** QR codes carry error correction. At level M, the usual choice, about 15% of the data can be restored, and at level Q about 25% ([QRcode.com](https://www.qrcode.com/en/about/error_correction.html)). Lose more than that and the code may not read.
- **Inside a PDF:** see the first question below.

![Two copies of the same QR code: the left keeps a blank white border four squares wide, the right is cropped to the edge, which can stop it from scanning.](qr-quiet-zone.png)

*A QR code made on a Mac for this guide. The quiet zone is the blank border; [QRcode.com](https://www.qrcode.com/en/howto/code.html) calls for four squares.*

## FAQ

### How do I read a QR code inside a PDF?

Turn the page into an image first. Screenshot the code with Shift-Command-4, or in the drag-and-drop app, drag the PDF, press ⇧ Shift and let go on PNG. Then read the PNG with Read QR Code, since the app can't read a PDF directly. To save every page as an image, see [how to convert a PDF to JPG on a Mac](https://yummyorange.com/blog/pdf-to-jpg-on-mac).

### Does reading a QR code open the link?

It depends on the method. The drag-and-drop app only copies the text. Safari opens the link when you choose that menu item. With an iPhone or iPad, the link opens on the phone.

### Who invented the QR code?

DENSO WAVE announced the QR Code in 1994, in work led by Masahiro Hara. The company kept its patent rights but said it wouldn't enforce them, so anyone can make and read QR codes ([QRcode.com](https://www.qrcode.com/en/history/)).

## Next steps

[Convert any file on your Mac](https://yummyorange.com/blog/convert-files-on-mac) without uploading it.

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
