---
title: "Image to Text on Mac: Copy Text from a Photo or Screenshot"
description: "Copy text from a photo or screenshot on a Mac: open it in Preview, drag over the words and choose Copy Text. Or save many images as .txt files, free."
date: "2026-12-07"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/image-to-text-on-mac"
slug: "image-to-text-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A café chalkboard menu on a busy street, handwritten in chalk with croissants, dips, cakes and coffee, the kind of picture people want to turn into text."
tags: ["image to text", "OCR", "Live Text", "screenshot", "Mac"]
lastUpdated: "2026-12-07"
---

To copy text from an image on a Mac, open the picture in Preview, drag across the words, Control-click and choose **Copy Text** ([Apple Preview User Guide](https://support.apple.com/guide/preview/interact-with-text-in-a-photo-prvw625a5b2c/mac)). Then paste anywhere with ⌘V. That's Live Text. It has been built into macOS since Monterey and reads the picture on your Mac ([Apple Newsroom](https://www.apple.com/newsroom/2021/10/macos-monterey-is-now-available/)).

These steps are for macOS Golden Gate (27). On Monterey (12), the menu item reads **Copy** instead of Copy Text ([Apple](https://support.apple.com/guide/preview/prvw625a5b2c/11.0/mac/12)). Is the text in a PDF, not a picture? See [how to copy text from a scanned PDF](https://yummyorange.com/blog/copy-text-from-scanned-pdf-on-mac).

> **Key Takeaways**
>
> - **Fastest:** open the photo or screenshot in Preview or Photos, drag over the text, Control-click, Copy Text. Nothing to install.
> - **Text that won't select** (a video, an app, a web picture): screenshot it with ⇧⌘4, then copy from the screenshot.
> - **Same job every day:** a Shortcuts Quick Action with Extract Text from Image copies the text from Finder.
> - **Keep the text as files, many pictures at once:** a free drag-and-drop app writes one .txt file per picture, right next to it.
> - **Need Word?** Nothing built into macOS turns a JPG into a .docx in one step. Paste into TextEdit, or make a PDF first.

## Which way should you use?

Methods 1 to 4 run on your Mac and upload nothing.

| Method | Best for | You get | Needs |
|---|---|---|---|
| 1. Live Text (Preview, Photos, Quick Look, Safari) | One picture, copy now | Text on the clipboard | macOS Monterey 12 or later |
| 2. Screenshot + Live Text | Text you can't select: videos, apps, web pictures | Text on the clipboard | macOS Monterey 12 or later |
| 3. Shortcuts Quick Action | The same job from Finder, again and again | Text on the clipboard | macOS Monterey 12 or later |
| 4. Drag-and-drop app | Many pictures, text kept as files | One .txt file per picture | macOS Ventura 13 or later, Apple silicon |
| 5. Online converters | Word or Excel output, any computer | A download | A browser; your picture is uploaded |

## Method 1: Live Text in Preview, Photos or Quick Look

Live Text finds the words in a photo or screenshot, so you can select them like normal text. Apple says Live Text uses "on-device machine learning, so user data is kept private" ([Apple Newsroom](https://www.apple.com/newsroom/2021/10/macos-monterey-is-now-available/), October 2021).

1. Open the photo or screenshot in **Preview**.
2. Hold the pointer over the text and drag across the words.
3. Control-click the selection and choose **Copy Text**.
4. Paste with ⌘V.

**Check:** paste into Notes. You should get words you can edit, not a picture.

- **In Photos:** open the photo, drag over the text, then press **⌘C** or Control-click and choose Copy Text ([Apple Photos User Guide](https://support.apple.com/guide/photos/live-text-interact-a-photo-pht6bc6bd5f5/mac)).
- **Straight from Finder:** select the picture, press **Space** for Quick Look and drag over the words ([MacRumors](https://www.macrumors.com/how-to/use-live-text-copy-share-text-images-mac/)).
- **On a web page:** in Safari, drag over the text in the picture, Control-click and choose **Copy** ([Apple Safari User Guide](https://support.apple.com/guide/safari/interact-with-text-in-a-picture-ibrw20183ad7/mac)).
- **Can't select anything?** In Preview, choose **Tools > Text Selection**. Then check that **Live Text** is on in System Settings > General > Language & Region ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/change-language-region-settings-intl163/mac)).
- Live Text "isn't available in all regions or languages," Apple says. Its [feature availability page](https://www.apple.com/macos/feature-availability/) lists them.

## Method 2: Screenshot it first (text you can't select)

Some text won't select: a paused video, an app's error message, a locked web picture. A screenshot turns it into a picture Live Text can read.

1. Press **Shift-Command-4 (⇧⌘4)** and drag over the text ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/take-a-screenshot-mh26782/mac)).
2. Double-click the screenshot on your desktop to open it in Preview.
3. Drag over the words, Control-click and choose **Copy Text**.

**Check:** paste with ⌘V.

- **Small print?** Zoom in before you take the screenshot. Bigger letters are easier to read.
- **A QR code, not words?** See [how to read a QR code from an image](https://yummyorange.com/blog/read-qr-code-from-image-on-mac).

![A medieval scribe in a brown robe copies a manuscript by hand at a slanted desk, captioned 'Me retyping a screenshot' above and 'when Live Text could copy it' below.](meme-scribe-retype.jpg)

*Base image: [“The Scribe at Work”](https://commons.wikimedia.org/wiki/File:The_Scribe_at_Work.jpg) by Jean Le Tavernier, 15th century, public domain, via Wikimedia Commons; caption added.*

## Method 3: A Shortcuts Quick Action in Finder

Shortcuts has an **Extract Text from Image** action, and it "supports all languages supported by Live Text" ([Apple](https://support.apple.com/en-us/106430)). Put it in a Quick Action and it's one Control-click away.

1. Open the **Shortcuts** app and choose **File > New Shortcut**.
2. Add the **Extract Text from Image** action, then **Copy to Clipboard**.
3. Click the Info button and select **Use as Quick Action**.
4. Choose Apple menu > System Settings > Privacy & Security > Extensions > Finder, and turn the shortcut on ([Apple Shortcuts User Guide](https://support.apple.com/guide/shortcuts-mac/launch-a-shortcut-from-another-app-apd163eb9f95/mac)).
5. In Finder, Control-click a picture and choose **Quick Actions >** your shortcut.

**Check:** paste with ⌘V.

- **New in Golden Gate:** Apple says the action "can now extract tables or lists from images." Golden Gate also adds a "When a screenshot is saved" automation, so a shortcut can run on every new screenshot ([Apple](https://support.apple.com/en-us/149045)).

## Method 4: Save the text as .txt files, many pictures at once

Live Text copies one selection at a time. To keep the text of a whole folder of photos or screenshots, YummyOrange writes it to files in one drag. It's a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Select the pictures in Finder. JPG, PNG, HEIC and TIFF all work.
2. Start dragging them, then press **⌘ Command**. The Tools wheel opens under the pointer.
3. Let go on **Extract Text**.

**Check:** a .txt file with the picture's name appears next to each one, so `IMG_4127.JPG` gets `IMG_4127.txt`. By default the new files also hang on the Clothesline under the menu bar.

![The Clothesline under a Mac's menu bar with three new text files pinned to the string, IMG_4127.txt, IMG_4131.txt and estimate.txt, each card showing the lines of text read from a picture.](app-still.webp)

*Three pictures in, three .txt files out, hung on the Clothesline.*

- **One file per picture.** A multi-page TIFF gives one file with every page, in order.
- **Sideways photos** are read the right way up.
- **Nothing is overwritten.** Run it again and you get `IMG_4127 2.txt`. Your picture isn't changed.
- **Private:** it uses Apple's own text recognition on your Mac. Nothing is uploaded, and there's no account.
- **No text in the picture?** It says "No text found in" the file's name and writes nothing.
- **Plain text only:** no fonts or layout. For Word, see the next section.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

### What our test run gave

On December 7, 2026 we ran Extract Text on three sample pictures made for this guide: a printed card at an angle on a table (JPG), a note saved sideways (HEIC) and a screenshot of a garden estimate (PNG).

![On the left, a sample picture of a printed 'Dahlia care' card lying at an angle on a wooden table; an orange arrow points to the right, where IMG_4127.txt shows the same seven lines as plain text.](photo-to-text.webp)

- Every line of all three came out, in order, including the sideways picture.
- Table cells landed on one line, split by spaces: "Labour, 4.5 days €1,620".
- "Martín" came out as "Martin", and long dashes (—) came out as hyphens (-). Check names and symbols before you send the text on.

## Need a Word file? (JPG to Word)

No built-in Mac tool turns a JPG into an editable Word document in one step, and YummyOrange doesn't either. Two routes work.

**Built in: paste into TextEdit**

1. Copy the text with Live Text (Method 1).
2. Paste it into a new TextEdit document.
3. Choose **File > Save**, pick a Word format in the **File Format** pop-up menu, then click Save ([Apple TextEdit User Guide](https://support.apple.com/guide/textedit/create-open-and-convert-documents-txtee6663a0e/mac)).

**With the free app: two separate steps**

1. **Step 1, picture to PDF:** drag one picture, press **⇧ Shift** and let go on **PDF**. For several pictures, press **⌘ Command** and let go on **Make PDF**, which writes "*first name* combined.pdf".
2. **Step 2, PDF to Word:** drag that PDF, press **⇧ Shift** and let go on **DOCX**.

**Check:** the .docx holds the recognized text, one paragraph per line and a page break between pictures. The picture itself isn't in it. More on step 2: [convert a PDF to Word on a Mac](https://yummyorange.com/blog/pdf-to-word-on-mac).

## Online image-to-text converters

Online tools work in any browser and some save Word or Excel files, but they upload your picture first. Their own pages, on December 7, 2026:

| Site | Free use | Takes | Gives |
|---|---|---|---|
| OnlineOCR.net | 5 files per hour without signing up; 50 free pages with an account | Pictures and PDFs up to 15 MB as a guest | Word, Excel, PDF, RTF or text |
| imagetotext.info | One picture at a time; batches need a plan from $6 a month | JPG, PNG, GIF, HEIC, PDF | Copied text, .txt or .docx |

*Sources: the home pages of [OnlineOCR.net](https://www.onlineocr.net/) and [the imagetotext.info site](https://www.imagetotext.info/).*

- OnlineOCR.net says guest uploads "will be deleted automatically after conversion."
- **IDs, contracts, bank letters:** use Methods 1 to 4, which keep the picture on your Mac.

## Common problems and fixes

- **Preview won't select the words:** choose Tools > Text Selection. Check Live Text is on in System Settings > General > Language & Region, and that your language is on Apple's list.
- **Wrong letters:** crop to the text and try again. See [how to crop an image on a Mac](https://yummyorange.com/blog/crop-image-on-mac).
- **A table turns into plain lines:** text recognition gives you lines, not cells. On Golden Gate, try the Shortcuts action (Method 3). For a scanned table that needs a spreadsheet, see [PDF to Excel on a Mac](https://yummyorange.com/blog/pdf-to-excel-on-mac).
- **"No text found" in the free app:** the picture has no text it can read. Try a sharper or bigger copy.
- **The photos are still on your iPhone:** [move them to your Mac](https://yummyorange.com/blog/transfer-photos-from-iphone-to-mac) first. HEIC files won't open elsewhere? [Convert HEIC to JPG](https://yummyorange.com/blog/heic-to-jpg-on-mac).

## FAQ

### How do I copy text from an image on a Mac?

Open it in Preview, drag across the words, Control-click and choose Copy Text. In Photos, press ⌘C instead.

### Is there a free image to text converter for Mac?

Yes, it's built in. Live Text works in Preview, Photos, Quick Look and Safari, and Shortcuts has an Extract Text from Image action. To save the text of many pictures as .txt files, the free app in Method 4 does it in one drag.

### How do I convert a JPG to text?

For a quick copy, use Live Text (Method 1). For a file, drag the JPG, press ⌘ Command and let go on Extract Text in the free app. You get a .txt file with the same name.

### Can a Mac copy handwritten text from a photo?

MacRumors says Live Text can copy a handwritten note from a photo and paste it as text ([MacRumors](https://www.macrumors.com/how-to/use-live-text-copy-share-text-images-mac/)). Check every word afterwards.

### Does Live Text upload my photos?

No. Apple says Live Text uses on-device machine learning, "so user data is kept private." The free app also reads pictures on your Mac. Online converters do upload.

### How do I get text from many images at once?

Drag them all onto Extract Text in the free app (Method 4). You get one .txt file per picture.

## Next steps

- [Copy text from a scanned PDF](https://yummyorange.com/blog/copy-text-from-scanned-pdf-on-mac) when the text is in a PDF.
- [Turn photos into one PDF](https://yummyorange.com/blog/jpg-to-pdf-on-mac) to share pages of a document.
- [Read a QR code from an image](https://yummyorange.com/blog/read-qr-code-from-image-on-mac) in a screenshot or photo.

*Steps follow Apple's Preview, Photos, Safari, Shortcuts, TextEdit and Mac User Guides for macOS Golden Gate (27), as of December 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude), and every YummyOrange claim was checked against the app's own code before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
