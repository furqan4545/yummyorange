---
title: "How to Convert a PDF to Word on a Mac: 5 Ways"
description: "Preview can't save a PDF as Word. Convert PDF to Word on a Mac with Word, Google Docs, Adobe, a free offline app or Pages, and see which ones upload your file."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/pdf-to-word-on-mac"
slug: "pdf-to-word-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A paperless work desk with an iMac, a MacBook and an iPad side by side."
tags: ["PDF", "Word", "DOCX", "Mac", "file conversion"]
lastUpdated: "2026-12-05"
---

To convert a PDF to Word on a Mac, open it in Word. Choose **File > Open**, pick the PDF, and Word makes an editable copy ([Microsoft Support](https://support.microsoft.com/en-us/word/opening-pdfs-in-word)). Preview can't do this job, because Word isn't on Apple's list of Preview export formats ([Apple Preview User Guide](https://support.apple.com/guide/preview/convert-image-file-types-prvw1012/mac)).

Don't have Word, or is the file private? The free methods below cover both cases. Converting other files too? See [how to convert files on a Mac](https://yummyorange.com/blog/convert-files-on-mac).

> **Key Takeaways**
>
> - **Have Word:** File > Open, pick the PDF, save the copy as .docx.
> - **Free, online:** Google Docs converts it, but uploads the file.
> - **Free, offline:** a drag-and-drop converter app keeps the PDF on your Mac.
> - **Preview:** no Word export. Copy the text into Pages, which saves Word files.
> - **Scanned PDF:** Google Docs reads it with text recognition (OCR). Keep the file to 2 MB or less.
> - **Check afterwards:** tables, footnotes and columns break most often.

## Which method should you use?

Find your kind of PDF in the left column.

| Your PDF | Use | Why |
|---|---|---|
| Mostly text, and you have Word | Word for Mac | One step, and the PDF stays untouched |
| Long, with images | Word for Mac | Stony Brook IT rates Google Docs weaker here |
| Heavy on tables | Word for Mac, then check every table | Google says tables are likely lost |
| No Word, nothing private | Google Docs | Free in the browser |
| Scanned (text won't select) | Google Docs | Reads the page with OCR |
| Confidential | Drag-and-drop app, or Preview + Pages | Never leaves your Mac |
| Several PDFs at once | Drag-and-drop app | Drag them all in one go |
| Just a paragraph or two | Preview + Pages | Copy and paste, nothing to install |

## Method 1: Word for Mac

Word opens a PDF as a new, editable document and leaves the original file unchanged ([Stony Brook IT](https://it.stonybrook.edu/help/kb/convert-pdf-to-word)). The feature reached the Mac in Word 16.29, in September 2019 ([Office Watch](https://office-watch.com/2019/so-called-edit-pdf-feature-is-coming-to-word-for-mac)).

1. Open Word.
2. Choose **File > Open** and pick the PDF.
3. Wait while Word converts it.
4. Choose File > Save As and keep the Word Document (.docx) format.

**Check:** the .docx is where you saved it, and the PDF hasn't changed.

- **It uploads the PDF.** Word for Mac sends the file to Microsoft to convert it, and Office Watch advises against doing this with confidential files ([Office Watch](https://office-watch.com/2019/so-called-edit-pdf-feature-is-coming-to-word-for-mac)).
- **It needs "connected experiences".** A Microsoft MVP says the Mac version always converts on a Microsoft server, and "connected experiences" must be turned on in Word's settings. Microsoft 365 subscriptions include the feature. It's unclear whether a one-time Office 2021 license does ([Microsoft Tech Community](https://techcommunity.microsoft.com/t5/office-for-mac/convert-pdf-to-editable-word-document/m-p/3221054), January 2025).
- **Weak spots:** tables with cell spacing, page colors and borders, tracked changes, frames, footnotes that span pages, endnotes, and PDF bookmarks, tags and comments. Pages that are mostly charts may turn into a single picture ([Microsoft Support](https://support.microsoft.com/en-us/word/opening-pdfs-in-word)).
- **Best on PDFs that are mostly text** ([Microsoft training](https://support.microsoft.com/en-us/word/training/edit-a-pdf)).

Microsoft's PDF help pages only list Windows versions of Word. That's why the Mac details above come from Office Watch and a Microsoft MVP (a volunteer expert, not Microsoft staff).

## Method 2: Google Docs (free, in your browser)

Google Docs reads a PDF with text recognition (OCR), so it can also handle scanned pages ([Google Drive Help](https://support.google.com/drive/answer/176692?hl=en)).

1. Upload the PDF to Google Drive.
2. Right-click it and choose **Open with > Google Docs**.
3. Choose **File > Download > Microsoft Word (.docx)** ([Stony Brook IT](https://it.stonybrook.edu/help/kb/convert-pdf-to-word)).

**Check:** the .docx downloads to your Mac, usually into your Downloads folder.

- **Keeps:** bold, italics, font size and type, line breaks.
- **Likely loses:** lists, tables, columns, footnotes and endnotes.
- **Works best with:** files of 2 MB or less, with text at least 10 pixels high.
- **Long documents with images:** Stony Brook IT rates this method weaker than Word.
- **It uploads the PDF** to your Google account.

## Method 3: A free drag-and-drop app (offline)

YummyOrange is a free, open-source (MIT) Mac app that converts the PDF on your Mac. Nothing is uploaded, and there's no server behind it. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes up about 7 MB.

1. Start dragging the PDF.
2. Press **⇧ Shift**. The Convert wheel opens under the pointer.
3. Let go on **DOCX**.

**Check:** a Word file with the same name appears beside the PDF, so report.pdf gives you report.docx. Open it in Word or Pages.

![A PDF is dragged across a Mac desktop, Shift opens a wheel of formats under the pointer, and dropping it on DOCX puts a Word file beside the original.](app-demo.gif)

- The text comes through as editable text. A very complex layout may need tidying in Word or Pages.
- Several PDFs? Select them all and drag them together.
- [Download the app](https://yummyorange.com/#download) or [read the code on GitHub](https://github.com/furqan4545/yummyorange).

![The Convert wheel is open under the pointer on a Mac desktop, with DOCX selected at the top and a bar below that reads Let go on a format.](app-still.webp)

*⇧ Shift opens the Convert wheel. ⌘ Command opens the other actions for that kind of file.*

Looking at other tools? See the roundup of [free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac).

## Method 4: Adobe Acrobat online

Adobe's online converter works in your browser. Drag the PDF in, then download the Word file ([Adobe](https://www.adobe.com/acrobat/resources/how-to-convert-pdf-to-word-on-mac.html)).

1. Open Adobe Acrobat's online PDF to Word tool.
2. Drag the PDF onto the page.
3. Download the .docx.

- **It uploads the PDF** to Adobe.
- **Trying a different site?** Fake converters exist. Read the safety section below first.

## Method 5: Preview and Pages (text only)

Preview opens PDFs, but it can only export them as HEIC, JPEG, JPEG-2000, OpenEXR, PDF, PNG or TIFF ([Apple Preview User Guide](https://support.apple.com/guide/preview/convert-image-file-types-prvw1012/mac)). It can still copy the text out, and Pages can save that text as a Word file ([Apple Support](https://support.apple.com/105050)).

![Meme of a bored man resting his cheek on his hand, captioned 'Searching Preview's export menu for Word' and 'JPEG, PNG, TIFF... zzz'.](meme-preview-no-word.jpg)

*Base photo: [“Boredom man”](https://commons.wikimedia.org/wiki/File:Boredom_man.jpg), [CC0](http://creativecommons.org/publicdomain/zero/1.0/deed.en), via Wikimedia Commons; caption added.*

1. Open the PDF in Preview.
2. Choose **Tools > Text Selection**.
3. Drag across the text. Hold **Option** while dragging to select just one column.
4. Choose **Edit > Copy** ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw1499/mac)).
5. Paste into a new Pages document, then choose **File > Export To > Word**.

- **You get the words, not the layout.** Images and the page design stay behind.
- **Password-protected PDF?** Enter the password first, or Preview won't let you copy.
- **Text won't select?** The page is probably a scan, which is a picture of text. Use Google Docs instead.
- **Nothing leaves your Mac.**

Need help with the Pages step? See [how to convert a Pages file to Word](https://yummyorange.com/blog/pages-to-word-on-mac).

## Why does the Word file look different?

The converter has to rebuild every page. A PDF stores fixed pages so it looks the same in any app and on any device ([Library of Congress](https://www.loc.gov/preservation/digital/formats/fdd/fdd000474.shtml)). A Word document reflows its text as you edit, so some shifting is normal.

Check tables and footnotes first, because Microsoft and Google both list them as weak spots.

- **Compare side by side.** Keep the PDF open next to the Word file and compare them before you send it.
- **Ask for the original.** PDFs that were made in Word convert best ([Office Watch](https://office-watch.com/2019/so-called-edit-pdf-feature-is-coming-to-word-for-mac)). If someone sent you the PDF, their Word file is better still.
- **Only changing a few words?** [Edit the PDF directly](https://yummyorange.com/blog/edit-pdf-on-mac) and skip the conversion.

## Is it safe to convert a PDF online?

Every online converter gets a copy of your file, and fake ones can harm you. In March 2025, the FBI's Denver field office warned that some fake free converters install malware, including ransomware. It also said they scan uploaded files for Social Security numbers, passwords, and bank and crypto details ([CBS Colorado](https://www.cbsnews.com/amp/colorado/news/fbi-online-file-converter-malware-steal-private-information), March 2025). The FBI asked victims to report it at [IC3.gov](https://www.ic3.gov).

Even the well-known methods upload your file:

| Method | Uploads your PDF? |
|---|---|
| Word for Mac | Yes, to Microsoft |
| Google Docs | Yes, to Google |
| Adobe Acrobat online | Yes, to Adobe |
| Drag-and-drop app | No |
| Preview + Pages | No |

Our advice: for contracts, tax forms or medical records, use one of the two offline methods.

## FAQ

### Can I convert a scanned PDF to Word on a Mac?

Yes, as long as the converter can recognize text (OCR). Google Docs can, and Google recommends files of 2 MB or less, with text at least 10 pixels high ([Google Drive Help](https://support.google.com/drive/answer/176692?hl=en)). To pull text out of scans, see [how to copy text from a scanned PDF on a Mac](https://yummyorange.com/blog/copy-text-from-scanned-pdf-on-mac).

### Will converting change my original PDF?

No. Word converts a copy, and Google Docs works on an uploaded copy. The drag-and-drop app writes a new .docx beside the PDF, and Preview only copies the text.

## More PDF jobs on a Mac

- Too big to email? [Compress a PDF to 1 MB](https://yummyorange.com/blog/compress-pdf-to-1mb-on-mac).
- Need pictures of the pages? [Convert a PDF to JPG](https://yummyorange.com/blog/pdf-to-jpg-on-mac).
- Sharing a private PDF? [Password-protect it](https://yummyorange.com/blog/password-protect-pdf-on-mac).

*Sources: menu paths and limits come from Apple, Google, Microsoft and Adobe pages, checked for this guide in December 2026. The Word for Mac details rely on Office Watch (2019) and a Microsoft MVP's forum reply (January 2025).*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
