---
title: "How to Convert PDF to JPG on Mac: Every Page, Free"
description: "Preview saves only one page. Convert every page of a PDF to JPG on a Mac with Shortcuts, Automator or a free drag-and-drop app, and see when PNG is better."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/pdf-to-jpg-on-mac"
slug: "pdf-to-jpg-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An open MacBook Pro seen from above on a white desk, with a ruler, a pencil and a notebook beside it."
tags: ["PDF to JPG", "PDF", "JPG", "Mac", "Shortcuts", "Preview"]
lastUpdated: "2026-12-05"
---

Preview turns a PDF page into a JPG, but **only one page**. For every page, build a Shortcuts Quick Action once, or drag the PDF onto a free app. Each page then becomes its own JPG, since a JPG holds a single image ([Adobe](https://www.adobe.com/acrobat/online/pdf-to-jpg.html), [PDF Expert](https://pdfexpert.com/how-to-convert-pdf-to-jpg)).

Converting other files too? See [how to convert any file on a Mac](https://yummyorange.com/blog/convert-files-on-mac).

> **Key Takeaways**
>
> - **One page:** Preview, File > Export, Format: JPEG.
> - **Every page, built in:** a Shortcuts Quick Action with "Make Image from PDF Page" (macOS Monterey or later).
> - **Every page, one drag:** a free app saves numbered JPGs next to the PDF.
> - **Text pages:** PNG keeps small text crisp. JPG makes smaller files.
> - **Online converters:** your PDF leaves your Mac, and the FBI warned in March 2025 about fake ones that deliver malware.

## Which method converts every page?

Every method below saves every page, except Preview.

<!-- UNIQUE INSIGHT: An every-page comparison across Preview, Shortcuts, a drag-and-drop app, Automator and Adobe. The research packet found no ranking page that offers one. -->

| Method | Every page? | Setup | Good to know |
|---|---|---|---|
| Preview | No, one page | None | Has a quality slider |
| Shortcuts Quick Action | Yes | Build once; macOS Monterey or later | Runs from Finder's right-click menu |
| Free drag-and-drop app | Yes | Install; macOS 13 or later, Apple silicon | Numbered JPGs at 200 DPI |
| Automator Quick Action | Yes | Build once, about ten steps | Older, still documented by Apple |
| Adobe online | Yes | None | Uploads your PDF |
| Acrobat desktop | Yes | Adobe's desktop app | File > Export to > Image > JPEG |

## Method 1: Preview (one page only)

Preview exports a PDF page as a JPG and lets you set the quality ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw1012/mac)). It saves one page, not the whole PDF, according to [iDownloadBlog](https://www.idownloadblog.com/2022/03/04/how-to-convert-pdf-to-image-mac/) and [Setapp](https://setapp.com/how-to/convert-pdf-to-jpg). Apple's guide doesn't mention the limit.

1. Open the PDF in Preview.
2. Choose **File > Export**.
3. Set Format to JPEG and drag Quality toward Best.
4. Click Save.

**Check:** one JPG appears where you saved it.

- Good for a one-page PDF.
- Need every page? Use Method 2 or 3.

![Meme of a cat yawning on a laptop keyboard, captioned 'Exported page 1 of 47 in Preview' above and '46 more to go' below.](meme-preview-one-page.jpg)

*Base photo: [“Cat on laptop yawning”](https://commons.wikimedia.org/wiki/File:Cat_on_laptop_yawning.jpg) by acebrand, [CC0](http://creativecommons.org/publicdomain/zero/1.0/deed.en), via Wikimedia Commons; caption added.*

## Method 2: Shortcuts Quick Action (every page, built in)

Shortcuts' **Make Image from PDF Page** action turns each page into its own image. Build the shortcut once, then run it from Finder ([iDownloadBlog](https://www.idownloadblog.com/2022/03/04/how-to-convert-pdf-to-image-mac/)). You need macOS Monterey or later, the first version with Shortcuts on the Mac ([TechCrunch](https://techcrunch.com/2021/06/07/apple-is-bringing-shortcuts-to-the-mac-and-starts-transition-from-automator)).

1. Open Shortcuts and create a new shortcut.
2. Add **Make Image from PDF Page** and set its format to JPEG.
3. Add **Save File** below it.
4. In the shortcut's details, turn on **Use as Quick Action** and choose Finder.
5. In Finder, Control-click (or right-click) a PDF and choose **Quick Actions >** your shortcut.

**Check:** you get one image per page.

- **Formats:** the action offers JPEG, PNG and HEIF, per [Matthew Cassinelli's action directory](https://matthewcassinelli.com/?p=12991).
- **Name it clearly**, for example "PDF to JPG", so it's easy to spot in the menu.

## Method 3: A free drag-and-drop app (every page, one drag)

Drag the PDF, press Shift, drop on JPG. YummyOrange, a free, open-source (MIT) Mac app, then saves every page as a numbered JPG. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Start dragging the PDF (several PDFs work too).
2. Press **⇧ Shift**. The Convert wheel opens under the pointer.
3. Let go on **JPG** (or PNG).

**Check:** the pages appear beside the PDF as "name page 1.jpg", "name page 2.jpg" and so on.

![A PDF being dragged on a Mac with the Convert wheel open under the pointer, which rests on JPG, and PNG, SVG, DOCX, TXT, Markdown, EPUB, PPTX and XLSX arranged around it.](app-demo.gif)

- **Size:** 200 DPI, fixed. A US Letter page comes out 1700 × 2200 pixels, A4 about 1653 × 2338. Very large pages stop at 6000 pixels on the long side.
- **Quality:** JPGs save at 90%.
- **Forms and markup:** filled-in forms, stamps and highlights are drawn in.
- **Where they go:** next to the PDF, not in a folder. Long PDF? Put it in its own folder first.
- **One-page PDF:** you get "name.jpg".
- **Privacy:** it all runs on your Mac. Nothing is uploaded.
- **Other formats:** the same wheel has SVG (each page as a drawing) and DOCX. For editable text, see [PDF to Word on a Mac](https://yummyorange.com/blog/pdf-to-word-on-mac).
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 4: Automator (if you already use it)

Automator's **Render PDF Pages as Images** action also saves every page, but [Setapp's walkthrough](https://setapp.com/how-to/convert-pdf-to-jpg) runs about ten steps. Apple still documents Automator, and Shortcuts can import its workflows ([Apple Automator User Guide](https://support.apple.com/guide/automator/welcome/mac)).

1. Open Automator, click New Document and choose **Quick Action**.
2. Set "Workflow receives current" to **PDF files** in **Finder**.
3. Add **Render PDF Pages as Images** and choose JPEG as the format.
4. Add **Move Finder Items** and pick a folder.
5. Save it with a name.
6. In Finder, Control-click a PDF and choose **Quick Actions >** that name.

**Check:** the folder fills with one JPG per page.

## Method 5: Adobe online or Acrobat

Adobe's free online tool converts every page to JPG, PNG or TIFF, but your PDF leaves your Mac ([Adobe](https://www.adobe.com/acrobat/online/pdf-to-jpg.html)). Adobe says the file is deleted unless you sign in.

- **Have Acrobat?** Choose **File > Export to > Image > JPEG** ([Adobe guide](https://www.adobe.com/acrobat/resources/how-to-convert-pdf-to-jpg-on-mac.html)).
- **Watch for fake converters.** In March 2025 the FBI's Denver field office warned that some free online converters hand back files carrying malware or ransomware, and scrape uploads for Social Security numbers, passwords and bank or crypto details ([CBS Colorado](https://www.cbsnews.com/colorado/news/fbi-online-file-converter-malware-steal-private-information/), [Malwarebytes](https://www.malwarebytes.com/blog/news/2025/03/warning-over-free-online-file-converters-that-actually-install-malware)).
- **FBI advice:** keep antivirus software current, and report incidents at IC3.gov.
- **Our advice:** keep contracts, IDs and tax forms on your Mac, and use a method above.

Comparing desktop tools? See [the best free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac).

## JPG or PNG for PDF pages?

Choose PNG for text, diagrams and line art. Choose JPG for photo-heavy pages or when file size matters.

- **JPG is lossy.** Typical settings compress an image about 10:1 to 20:1 ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000017.shtml)).
- **Scanned black-and-white pages:** the Library of Congress says JPEG modes "do not work well with bitonal" images like these.
- **PNG is lossless.** MDN advises: "For screenshots, diagrams, logos, and line art, prefer lossless encoding, as blurring and colored fringes around text and sharp edges are very visible" ([MDN](https://developer.mozilla.org/en-US/docs/Web/Media/Guides/Formats/Image_types)).
- **PNG costs space:** expect bigger files.

## FAQ

### Can Finder's Convert Image turn a PDF into JPGs?

Not that Apple documents. Apple describes Finder's Convert Image Quick Action for image files, such as HEIC to JPEG, and doesn't mention PDFs ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/mchl97ff9142/mac)). The "Convert Image" in Cult of Mac's guide is a separate shortcut you download, and it does split a PDF into one image per page ([Cult of Mac](https://www.cultofmac.com/how-to/pdf-to-jpg)). For photos, see [HEIC to JPG on a Mac](https://yummyorange.com/blog/heic-to-jpg-on-mac).

### How do I convert a password-protected PDF?

Have the password first. In Preview, the owner password and permissions (opening, printing, changes) live under **File > Edit Permissions** ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw587dd90f/mac)). In the drag-and-drop app, drag the PDF, press ⌘ Command, let go on **Remove Password**, and convert the unlocked copy.

### What resolution will the JPGs be?

It depends on the method.

- **Shortcuts:** 300 dpi by default, according to Matthew Cassinelli (one source).
- **Drag-and-drop app:** 200 DPI, fixed.
- **Preview:** Apple's guide mentions only a quality slider. Setapp also reports a resolution setting.

### How do I turn the JPGs back into one PDF?

Follow [how to combine images into one PDF on a Mac](https://yummyorange.com/blog/jpg-to-pdf-on-mac). In the drag-and-drop app, Make PDF turns the pictures back into one PDF.

## Next steps

- [Resize the images](https://yummyorange.com/blog/resize-images-on-mac) before you email or post them.
- [Compress a PDF to 1 MB](https://yummyorange.com/blog/compress-pdf-to-1mb-on-mac) when the upload has to stay a PDF.
- [Copy text from a scanned PDF](https://yummyorange.com/blog/copy-text-from-scanned-pdf-on-mac) when you need the words, not pictures.

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
