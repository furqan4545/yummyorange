---
title: "How to Copy Text from a Scanned PDF on a Mac (5 Free Ways)"
description: "Copy text from a scanned PDF on a Mac with Preview's Live Text, Embed Text, a screenshot, Google Docs or a free offline app. Includes a macOS version table."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/copy-text-from-scanned-pdf-on-mac"
slug: "copy-text-from-scanned-pdf-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An open Epson flatbed scanner with its lid up, the kind of device that turns paper pages into scanned PDFs."
tags: ["scanned PDF", "OCR", "Live Text", "Preview", "Mac"]
lastUpdated: "2026-12-05"
---

On macOS Ventura or later, Preview can copy text straight off a scan. Open the PDF in Preview, choose **Tools > Text Selection**, drag across the words and press **⌘C** ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw625a5b2c/mac)). Apple's Live Text reads the scanned page for you ([WWDC22](https://developer.apple.com/videos/play/wwdc2022/10089/)).

Scans need this because a scanned PDF is a picture of a page. Until text recognition (OCR) runs, it holds no letters to copy ([Apple](https://support.apple.com/guide/preview/prvw1ddb1cdf/mac)). Need to change the words in a PDF that already has real text? See [how to edit PDF text on a Mac](https://yummyorange.com/blog/edit-pdf-on-mac).

> **Key Takeaways**
>
> - **One passage:** in Preview, Tools > Text Selection, drag, ⌘C (macOS Ventura or later).
> - **The whole PDF:** File > Export with **Embed Text** ticked saves a copy you can select and search in any PDF viewer (macOS Sonoma or later).
> - **Many pages or files:** a free drag-and-drop app writes every page to a .txt file, several PDFs at once.
> - **Older Mac:** screenshot the text, open it in Preview, choose Copy Text (macOS Monterey or later).
> - **Private papers:** Preview works on your Mac. Google Docs and Adobe's online tool upload the file.

## Is it a scan, or a protected PDF?

Scans and protected PDFs both refuse to copy, and they need different fixes.

![A tabby cat stares at the camera, puzzled, captioned 'It says .PDF' and 'So why can't I select one word?'](meme-cat-scan.jpg)

*Base photo: [“Felis catus, Gračac (HR) -- 2022 -- 0025”](https://commons.wikimedia.org/wiki/File:Felis_catus,_Gra%C4%8Dac_(HR)_--_2022_--_0025.jpg) by Anil Öztas, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0), via Wikimedia Commons; caption added; shared under the same licence.*

<!-- UNIQUE INSIGHT: Apple documents that the Embed Text option appears only when a file has no recognized text, which turns Preview's Export sheet into a quick scan detector. -->

- **You can't select a single word:** it's most likely a scan, a picture with no text layer.
- **Words highlight, but nothing pastes:** it's probably not a scan. The PDF may need a password before it allows copying. In Preview, choose **Tools > Show Inspector** and check **Encryption** ([Apple](https://support.apple.com/guide/preview/prvw1499/mac)).
- **Quick test on macOS Sonoma or later:** in Preview, choose **File > Export**. The **Embed Text** box appears only when the file has no recognized text ([Apple](https://support.apple.com/guide/preview/prvw1ddb1cdf/mac)).

## Which method should you use?

Pick by your macOS version and by whether the file may leave your Mac. To find your version, choose Apple menu > About This Mac.

<!-- UNIQUE INSIGHT: One table mapping each method to the macOS version it needs and whether the file leaves the Mac. None of the five top results reviewed in the research packet has a version table. -->

| Method | macOS needed | Stays on your Mac? | Covers | You get |
|---|---|---|---|---|
| 1. Preview Text Selection | Ventura 13 or later | Yes | Text you select | Copied text |
| 2. Preview Embed Text | Sonoma 14 or later (some Ventura Macs too) | Yes | Whole PDF, one file at a time | A searchable PDF copy |
| 3. Drag-and-drop app | Ventura 13 or later, Apple silicon | Yes | Every page, several files at once | A .txt file |
| 4. Screenshot + Live Text | Monterey 12 or later | Yes | One area at a time | Copied text |
| 5. Google Docs | Any Mac with a browser | No, uploads to Google | Whole PDF, up to 2 MB | A Google Doc |

## Method 1: Select and copy in Preview (macOS Ventura or later)

Since macOS Ventura, Apple's PDF engine runs Live Text on scanned pages, so you can select words on a scan like normal text ([WWDC22](https://developer.apple.com/videos/play/wwdc2022/10089/)).

1. Open the scanned PDF in Preview.
2. Choose **Tools > Text Selection**.
3. Drag across the words you want.
4. Press **⌘C**, then paste anywhere with ⌘V.

**Check:** paste into Notes. You should get editable text, not a picture.

- Live Text runs on your Mac. Apple says it uses "on-device machine learning, so user data is kept private" ([Apple Newsroom](https://www.apple.com/newsroom/2021/10/macos-monterey-is-now-available/), October 2021).
- The text isn't saved into the PDF. To keep it, use Method 2.
- Live Text "isn't available in all regions or languages" ([Apple](https://support.apple.com/guide/preview/prvw625a5b2c/mac)). Check [Apple's feature availability page](https://www.apple.com/macos/feature-availability/) for yours.

## Method 2: Make the whole PDF copyable with Embed Text

Preview's **Embed Text** option "scans for text and embeds it in the PDF so that it can be selected in any PDF viewer" ([Apple](https://support.apple.com/guide/preview/prvw1ddb1cdf/mac)).

1. Open the scan in Preview.
2. Choose **File > Export**.
3. Tick **Embed Text**.
4. **Save under a new name**, such as `contract-ocr.pdf`, so the original stays untouched.
5. Click Save.

**Check:** open the new file and press ⌘F. Search now finds words on the page.

- Needs macOS Sonoma or later. Some Ventura Macs have it too.
- No Embed Text box? The file already has recognized text, so it isn't a pure scan.
- One PDF at a time. For a stack of scans, use Method 3.

## Method 3: Save every page as text with a free app

YummyOrange, a free, open-source (MIT) Mac app, turns whole scans into plain text in one drag. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Start dragging the scanned PDF. Several files work too.
2. Press **⌘ Command** to open the Tools wheel under the pointer.
3. Let go on **Extract Text**.

**Check:** a `.txt` file with the same name appears beside the PDF, holding the text page after page.

![The Tools wheel open under a PDF being dragged on a Mac, with the pointer on Extract Text and Compress, Split Pages and Add Password around it.](app-demo.gif)

- Runs on your Mac with Apple's Vision text recognition. Nothing is uploaded, and it works offline.
- Sideways pages are read the right way up.
- Pages that already have real text are copied, not re-read.
- On macOS 15 or later, it detects the language by itself.
- Your PDF isn't changed, and it doesn't become searchable. For a searchable PDF, use Method 2.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 4: Screenshot the text (macOS Monterey or later)

Live Text has read images since macOS Monterey ([Apple Newsroom](https://www.apple.com/newsroom/2021/10/macos-monterey-is-now-available/)). On Monterey, or when the scan is open in another app, a screenshot gets the text out.

1. Press **Shift-Command-4 (⇧⌘4)** and drag over the text.
2. Open the screenshot in Preview.
3. Select the text, Control-click it and choose **Copy Text** ([Apple](https://support.apple.com/guide/preview/prvw625a5b2c/mac)).

**Check:** paste with ⌘V.

- One area at a time, so it's slow for long documents.
- Small print? Zoom in before the screenshot so the letters come out bigger.

## Method 5: Google Docs (any Mac, online)

Google Docs runs OCR on Google's servers, so it works on any Mac with a browser. Your file goes to Google, so think twice before uploading tax forms, IDs or contracts.

1. Upload the PDF to Google Drive.
2. Control-click it and choose **Open with > Google Docs** ([Google Drive Help](https://support.google.com/drive/answer/176692)).

**Check:** a new Google Doc opens with the recognized text.

- Keep the file at 2 MB or smaller. Too big? [Compress the PDF](https://yummyorange.com/blog/compress-pdf-to-1mb-on-mac) first, then make sure the text still looks sharp.
- Lists, tables, columns and footnotes usually get lost.

## How do you get cleaner text from a scan?

Sharper scans give fewer typos. Google's tips for its own OCR make a good checklist for any method ([Google Drive Help](https://support.google.com/drive/answer/176692)):

- Sharp, evenly lit pages with strong contrast
- Common fonts
- Text at least 10 pixels tall
- Pages right side up

Whatever you use, check names and numbers against the page before you rely on the copied text.

## FAQ

### Why won't Preview select text on my scan?

Preview needs macOS Ventura or later, the Text Selection tool (Tools > Text Selection) and a language Live Text supports ([Apple](https://support.apple.com/guide/preview/prvw625a5b2c/mac)). On an older Mac, use Method 4 or 5. If one page refuses, screenshot that page (Method 4) or export the file with Embed Text (Method 2).

### Can I copy text from a photo of a document?

Yes. Open the photo in Preview, select the text, Control-click and choose Copy Text, as in Method 4 (macOS Monterey or later). The app in Method 3 also reads JPG, PNG and HEIC photos, and every page of a multi-page TIFF. To turn photos of pages into one PDF, see [how to combine images into a PDF](https://yummyorange.com/blog/jpg-to-pdf-on-mac).

### What about Adobe Acrobat?

Adobe has a free online OCR tool and a desktop app.

- **Online:** takes PDFs only. Files are processed on Adobe's servers, and you sign in to download the result ([Adobe](https://www.adobe.com/acrobat/online/ocr-pdf.html)).
- **Desktop:** the Edit PDF tool runs OCR automatically, then you choose File > Save As ([Adobe](https://www.adobe.com/acrobat/how-to/ocr-software-convert-pdf-to-text.html)). Adobe sells Acrobat as Standard and Pro plans.

### Is it legal to copy text from a scanned book?

Copying from a scan doesn't change who owns the words. In the US, fair use depends on four factors: your purpose, the kind of work, how much you copy and the effect on the market ([US Copyright Office](https://www.copyright.gov/fair-use/)).

## The bottom line

Preview is the place to start: it's free, built in and keeps the file on your Mac. Check the copied names and numbers before you send them anywhere.

Related guides:

- [Convert a PDF to Word on a Mac](https://yummyorange.com/blog/pdf-to-word-on-mac)
- [Password-protect a PDF on a Mac](https://yummyorange.com/blog/password-protect-pdf-on-mac)
- [Read a QR code from an image on a Mac](https://yummyorange.com/blog/read-qr-code-from-image-on-mac)

*Written by the team that makes the app in Method 3. Steps checked against Apple, Google and Adobe help pages in December 2026.*

*Cover photo: [“Epson V850 scanner open 20230920”](https://commons.wikimedia.org/wiki/File:Epson_V850_scanner_open_20230920.jpg) by Santeri Viinamäki, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
