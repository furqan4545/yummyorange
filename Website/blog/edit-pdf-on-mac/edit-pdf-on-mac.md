---
title: "How to Edit PDF Text on a Mac: 4 Ways That Work"
description: "Preview can't change existing PDF text on a Mac. Edit it in place with a free app or Acrobat, or convert it in Word or Google Docs. Skip the white-box trick."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/edit-pdf-on-mac"
slug: "edit-pdf-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A MacBook open on a wooden desk in front of a dark wall."
tags: ["Edit PDF", "PDF", "Mac", "Preview", "macOS"]
lastUpdated: "2026-12-05"
---

Preview can't change the words already in a PDF. Apple's own guide says "you can't edit the text of a PDF in Preview" ([Apple Preview User Guide](https://support.apple.com/guide/preview/annotate-a-pdf-prvw11580/mac)). It can only add new text on top.

To change existing text, edit the PDF in an app that rewrites the PDF itself, or convert it to Word or Google Docs, fix it there and save a new PDF. The popular shortcut, a white box over the old words, leaves them in the file.

> **Key Takeaways**
>
> - **Preview can't change existing text.** It adds text boxes, signatures and form entries on top.
> - **Free, in place:** a drag-and-drop app edits the PDF's own lines, on your Mac.
> - **By converting:** Word for Mac, or Google Docs for free. Complex layouts may not survive.
> - **Paid:** Acrobat Standard from US$14.99 a month (annual plan). The free Reader can't edit text.
> - **Skip the white box.** The old words stay in the file, and search still finds them.

## Which tool can edit PDF text on a Mac?

Four tools change the actual words. Preview and Pages don't.

| Tool | Changes existing words? | Cost | Watch out for |
|---|---|---|---|
| Free drag-and-drop app | Yes, line by line | Free, open source | macOS 13+ on Apple silicon |
| Word for Mac | Yes, after converting | Needs Word | Scans convert badly |
| Google Docs | Yes, after converting | Free | Uploads to Drive; tables and columns may be lost |
| Adobe Acrobat | Yes, in place | From US$14.99/month | Free Reader can't edit text |
| Preview | No, adds text on top | Built in | Can't fix a typo in place |
| Pages | No, can't open PDFs | Built in | Ignore advice saying it can |

**Rule of thumb:** fix a few lines in place. Rewriting whole paragraphs? Convert to Word or Google Docs.

## Can Preview edit PDF text on a Mac?

No. Clicking existing text only selects it, and the Text tool adds a new box on top.

![Meme of Edvard Munch's The Scream, captioned 'Me: clicks PDF text to fix one typo' and 'Preview: here's a new text box instead'.](meme-preview-text-box.jpg)

*Base image: [“The Scream”](https://commons.wikimedia.org/wiki/File:Edvard_Munch,_1893,_The_Scream,_oil,_tempera_and_pastel_on_cardboard,_91_x_73_cm,_National_Gallery_of_Norway.jpg) by Edvard Munch (1893), public domain, via Wikimedia Commons; caption added.*

- **Preview:** adds text boxes, signatures, form entries and redactions ([Apple](https://support.apple.com/guide/preview/annotate-a-pdf-prvw11580/mac)).
- **Pages:** can't open a PDF at all. Apple: "You can't open PDFs in Pages" ([Apple Pages User Guide](https://support.apple.com/guide/pages/open-or-close-a-document-tancdeedb11c/mac)). Some forum answers still suggest it.
- **Acrobat Reader:** free, but it can't edit text ([Adobe](https://www.adobe.com/acrobat/pdf-reader.html)).

### Only need to add text? Use Preview

1. Open the PDF in Preview.
2. Click **Show Markup Toolbar**, then the **Text** tool.
3. Type, then drag the box into place.
4. Choose **File > Save**. The text box stays editable.

To make it permanent (flattened into the page), choose **File > Print**, then **Save as PDF** ([Adobe's Mac guide](https://www.adobe.com/acrobat/hub/how-to-edit-pdfs-on-a-mac.html)).

## Don't hide old text under a white box

<!-- UNIQUE INSIGHT: Connects the common "cover it with a white box in Preview" editing workaround to NSA redaction guidance and the 2022 deredaction study; the ranking competitors in the research packet don't cover this risk. -->

A white box hides words on screen only. The old text stays in the file, where search, copy and paste can still reach it.

- **Known since 2005:** NSA guidance warned that covering text with boxes doesn't redact it ([Nextgov](https://nextgov.com/people/2006/01/nsa-issues-redacting-guidelines/234046)).
- **Removing something private?** Use Preview's Redact tool (macOS Big Sur or later), save, then search the new file for the old words.
- **Why check:** a 2022 study tested 11 redaction tools, Acrobat included, and undid hundreds of real-world PDF redactions ([Bland, Iyer and Levchenko, arXiv](https://arxiv.org/abs/2206.02285)). In a 2020 test of Preview's tool, text running off the page survived ([Eclectic Light](https://eclecticlight.co/2020/12/11/how-effective-and-safe-is-previews-redaction-tool/)).
- **Changing words?** Use one of the four methods below.

## Method 1: Edit the text in place with a free app

YummyOrange, a free, open-source (MIT) Mac app, changes the PDF's own lines instead of adding text on top. Disclosure: we make it.

1. Start dragging the PDF and press **⌘ Command**. The wheel of PDF actions opens under the pointer.
2. Let go on **Edit PDF…**.
3. Click a line and change its words, or add new text.
4. Save.

**Check:** "invoice edited.pdf" (your file's name plus "edited") appears beside the original.

![The Edit PDF window on a Mac with a quote open and its title line selected for editing, shown in the PDF's own font.](app-demo.gif)

- Also adds and moves text, highlights and signs.
- Checks that nothing else moved.
- Runs on your Mac. Nothing is uploaded.
- Needs macOS 13 Ventura or later on Apple silicon. About 7 MB.
- [Download the free app](https://yummyorange.com/#download) or [read its source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 2: Convert it in Word for Mac

Word turns the PDF into an editable document, and Microsoft says "the original PDF won't be changed at all" ([Microsoft Support](https://support.microsoft.com/en-us/word/training/edit-a-pdf)).

1. In Word, choose **File > Open** and pick the PDF.
2. Wait while Word converts it.
3. Edit the text.
4. Choose **File > Save As** and set File Format to PDF.

**Check:** page through the new PDF next to the original.

- Works best on mostly-text PDFs. Scans convert badly ([Stony Brook University IT](https://it.stonybrook.edu/help/kb/convert-pdf-to-word), March 2026).
- A 2019 Office Watch report said Word for Mac sends the PDF to Microsoft's servers to convert it ([Office Watch](https://office-watch.com/2019/so-called-edit-pdf-feature-is-coming-to-word-for-mac)). No newer source confirms it either way, so think twice with private files.
- Step by step: [convert a PDF to Word on a Mac](https://yummyorange.com/blog/pdf-to-word-on-mac).

## Method 3: Convert it in Google Docs (free)

Google Docs turns a PDF into an editable doc in your browser. It's free, but the PDF goes into your Google Drive first ([Google Drive Help](https://support.google.com/drive/answer/176692?hl=en)).

1. Upload the PDF to Google Drive.
2. Right-click it and choose **Open with > Google Docs**.
3. Edit the text.
4. Choose **File > Download > PDF Document**.

**Check:** compare the downloaded PDF with the original.

- **Likely kept:** bold, italics, font, line breaks.
- **Likely lost:** lists, tables, columns, footnotes.
- **Best results:** Google suggests text at least 10 pixels tall and files of 2 MB or less.

## Method 4: Edit it in Adobe Acrobat (paid)

Acrobat Standard, Pro and Studio edit text right inside the PDF. The free Reader can't: Adobe says text and image editing "requires an Adobe Acrobat Standard or Adobe Acrobat Pro subscription" ([Adobe](https://www.adobe.com/acrobat/pdf-reader.html)).

- **Standard:** US$14.99/month
- **Pro:** US$19.99/month
- **Studio:** US$24.99/month

All on an annual plan billed monthly, per [Adobe's pricing page](https://www.adobe.com/acrobat/pricing.html) on December 5, 2026. Check the current price before you buy.

## Why do edited words come out in the wrong font?

Most PDFs carry only the letters they use, a practice called font subsetting. "Subsetting inhibits the editing of PDF documents," says [PDF Tools AG](https://www.pdf-tools.com/pdf-knowledge/font-subsetting-how-it-works-when-use/).

- Type a letter the PDF never used, and the editor has to find it somewhere else.
- **Free app (Method 1):** a missing letter, like "€", is brought in from a font on your Mac.

![A still of the Edit PDF window with a quote's title line selected for editing, set in the PDF's own font.](app-still.webp)

*In the free app, the line you're editing shows in the PDF's own font.*

## How do you edit a scanned PDF?

A scan is a picture of text, so there are no words to edit until text recognition (OCR) adds them. Preview can add them for free ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw1ddb1cdf/mac)).

1. Open the scan in Preview.
2. Choose **File > Export**.
3. Select **Embed Text**, then click Save.

- **No Embed Text option?** Preview only shows it when the PDF has no recognized text yet, so yours may already be editable.
- **Then edit it:** the free app edits recognized text, and new words use the closest matching font. Without OCR, it can only add text.
- **Converting instead?** Word converts scans badly. Google Docs runs its own recognition.

Just need the words out? [Copy text from a scanned PDF](https://yummyorange.com/blog/copy-text-from-scanned-pdf-on-mac).

## FAQ

### Does editing overwrite my original PDF?

Not with the free app, Word or Google Docs. The app saves a new "edited" copy beside the original, Word leaves the PDF untouched, and Google Docs makes a separate doc. Preview's **File > Save** writes into the file you opened, so duplicate it first if you want a clean copy.

### Can I edit a password-protected PDF?

Remove the password first. In the free app, drag the PDF, press ⌘ Command, let go on **Remove Password** and type it. Then edit the unlocked copy. To lock it again, see [how to password-protect a PDF on a Mac](https://yummyorange.com/blog/password-protect-pdf-on-mac).

### Can I edit a digitally signed PDF?

Editing breaks the signature. Adobe says changing a digitally signed PDF invalidates it ([Adobe](https://helpx.adobe.com/acrobat/kb/edit-signed-PDF.html)). Ask the signer for a corrected, re-signed copy instead.

## The bottom line

Preview adds text but can't change it. Pick a method from the table above, then open the saved PDF and search it before you send it.

More PDF guides:

- [Compress a PDF to 1 MB on a Mac](https://yummyorange.com/blog/compress-pdf-to-1mb-on-mac)
- [Convert a PDF to JPG, every page](https://yummyorange.com/blog/pdf-to-jpg-on-mac)
- [Combine images into one PDF](https://yummyorange.com/blog/jpg-to-pdf-on-mac)
- [Remove metadata before you share a file](https://yummyorange.com/blog/remove-metadata-on-mac)

*Written by the team that builds the free app in Method 1. Its details come from the app's source code; every other claim links to its source. Checked December 5, 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
