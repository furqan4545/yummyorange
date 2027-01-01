---
title: "How to Convert Word to PDF on Mac (Even Without Word)"
description: "Convert Word to PDF on a Mac with File > Save As > PDF in Word, or free in Pages if you have no Word. PowerPoint and Excel too, with steps for each."
date: "2026-12-07"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/word-to-pdf-on-mac"
slug: "word-to-pdf-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A thick stack of paper sheets, a few of them blue, yellow and green, held in a black ring binder."
tags: ["Word to PDF", "DOCX to PDF", "PowerPoint to PDF", "Excel to PDF", "Mac"]
lastUpdated: "2026-12-07"
---

To convert a Word document to PDF on a Mac, open it in Word, choose **File > Save As**, set **File Format** to **PDF** and click **Export** ([Microsoft](https://support.microsoft.com/en-us/office/save-or-convert-to-pdf-on-your-mac-aa183751-1f09-4b8b-88a4-099a0c7528da)). No Word? Drag the file onto the Pages icon and choose **File > Export To > PDF** ([Apple](https://support.apple.com/guide/pages/export-to-word-pdf-or-another-file-format-tance1161f26/mac)). Pages comes free with every new Mac ([Apple](https://support.apple.com/en-us/125029)).

These steps are for macOS Golden Gate (27). Apple's Mac guide shows the same Print menu on Tahoe (26) and Sequoia (15). Microsoft's Word and Excel steps cover Microsoft 365, 2024 and 2021 for Mac. Other formats? See [how to convert files on a Mac](https://yummyorange.com/blog/convert-files-on-mac).

> **Key Takeaways**
>
> - **Have Word:** File > Save As > File Format: PDF > Export. Give the PDF a new name.
> - **No Office:** Pages, Keynote and Numbers open Word, PowerPoint and Excel files and export PDFs. Free with every new Mac.
> - **Slides with notes or handouts:** PowerPoint for Mac can't. Keynote can.
> - **Excel:** set Fit to 1 page wide first, or wide sheets can spill onto extra pages.
> - **One drag, no Office:** a free app turns all three into PDFs. Slides and sheets come out well; Word text gets new A4 or Letter pages, without headers or footers.

## Which way should you convert?

Pick by what you have installed and how exact the pages must be.

| Method | Best for | Layout | Needs |
|---|---|---|---|
| Word, PowerPoint, Excel: Save As > PDF | The exact layout | Same as Office | Office |
| Pages, Keynote, Numbers: Export To > PDF | No Office; slide notes and handouts | Apple's version; missing fonts swapped | Free Apple apps |
| TextEdit: Export as PDF | A plain one-page letter | Pictures and heading styles can drop | Built in |
| Free drag-and-drop app | Decks and sheets with no Office, many files at once | Slides kept; sheets as tables; Word re-laid out | Free app |

## Word to PDF in Word: Save As (exact layout)

Word keeps your formatting when it saves a PDF ([Microsoft](https://support.microsoft.com/en-us/office/save-or-convert-to-pdf-on-your-mac-aa183751-1f09-4b8b-88a4-099a0c7528da)).

1. Open the document in Word.
2. Choose **File > Save As**.
3. Type a new name. Microsoft says to give the PDF a different name than the original.
4. Set **File Format** to **PDF**.
5. Pick **Best for electronic distribution and accessibility** or **Best for printing**.
6. Click **Export**.

**Check:** open the PDF in Preview and click a link.

- **Links:** on a Mac, "Best for printing" may not convert links correctly, so Syracuse University tells you to use the other option ([Syracuse ITS](https://itsaccessibility.syr.edu/accessible-documents/creating-accessible-pdf-files/saving-as-an-accessible-pdf/)).
- **That option uploads:** Word sends the file "to a secure Microsoft service over the internet for conversion" and says it stores none of it ([Microsoft](https://support.microsoft.com/en-us/office/create-accessible-pdfs-064625e0-56ea-4e16-ad71-3aa33bb4b7ed)).
- **Password-protected file?** With the online option, Word saves the PDF "with the protection removed" (same page).
- **Emailing it?** **File > Share > Send PDF** makes the PDF and attaches it to a new email.

## No Word? Open it in Pages

Pages opens .docx and .doc files and saves them as PDF ([Apple](https://support.apple.com/guide/pages/open-or-close-a-document-tancdeedb11c/mac)).

1. Drag the Word file onto the **Pages** icon. (Double-clicking opens Word, if you have it.)
2. A missing-font note? Click it, or choose **Format > Font > Replace Fonts**.
3. Choose **File > Export To > PDF**.
4. Pick an **Image Quality** (higher means a bigger file) and save.

**Check:** page through the PDF. Apple doesn't say whether Pages keeps Word's page size, headers and footers.

## TextEdit: only for plain letters

1. In TextEdit, choose **File > Open** and pick the Word file.
2. Choose **File > Export as PDF** ([Apple](https://support.apple.com/guide/textedit/create-open-and-convert-documents-txtee6663a0e/mac)).

TextEdit is built on Apple's Cocoa text system ([Apple Developer](https://developer.apple.com/library/archive/samplecode/TextEdit/Introduction/Intro.html)). We ran that text system on our sample Word estimate with the Mac's built-in `textutil` command:

- Title and headings came out as 12-point Times.
- The numbered list turned into bullets.
- The picture, the footnote and the link were gone.
- The table stayed.

![Joseph Ducreux's self-portrait as a mocker: a grinning man in a wide black hat and a brown coat points straight at the viewer, captioned 'Opens the Word file in TextEdit' at the top and 'Every heading is now 12-point Times' at the bottom.](meme-textedit-times-mocker.jpg)

*Base image: [“Self-Portrait in a Mocking Pose”](https://commons.wikimedia.org/wiki/File:Joseph_Ducreux_-_Self-portrait_of_the_artist_as_a_mocker.jpg) by Joseph Ducreux, 1793, public domain, via Wikimedia Commons; caption added.*

Fine for a short letter. For anything with pictures or styles, use Pages.

## PowerPoint to PDF: notes and handouts

### In PowerPoint

1. Choose **File > Export** (or **File > Save As**).
2. Set **File Format** to **PDF** and click **Export** ([Microsoft](https://support.microsoft.com/en-us/office/save-powerpoint-presentations-as-pdf-files-9b5c786b-9c6e-4fe6-81f6-9372f77c47c8)).

- **Not on a Mac:** notes, handouts, hidden slides and a smaller-file option "aren't available" (same page).
- **Links:** Microsoft's own pages disagree on whether the Mac app keeps them. If yours break, save to OneDrive and download the PDF from PowerPoint for the web, which keeps links.
- **Sharper pictures:** **PowerPoint > Preferences > General**, then **Print Quality (Paper/PDF)**.

### Need notes or handouts? Use Keynote

1. Drag the .pptx onto the **Keynote** icon ([Apple](https://support.apple.com/guide/keynote/open-or-close-a-presentation-tan72232b56/mac)).
2. Choose **File > Export To > PDF**. Tick presenter notes and skipped slides to include them ([Apple](https://support.apple.com/guide/keynote/export-to-powerpoint-or-another-file-format-tana0d19882a/mac)).
3. **Handouts:** choose **File > Print**, click **Handout** or **Grid**, set slides per page, then **PDF > Save as PDF** ([Apple](https://support.apple.com/guide/keynote/print-a-presentation-tan343d4b90d/mac)).

## Excel to PDF: fit the sheet first

### In Excel

1. On the **Page Layout** tab, select **Page Setup**.
2. Under **Scaling**, choose **Fit to** 1 page wide by 1 tall ([Microsoft](https://support.microsoft.com/en-us/excel/print-a-sheet-on-just-one-page-in-excel-for-mac)).
3. Long list? Use 1 wide by 9999 tall. The columns fit; the rows run on.
4. Click **OK**, then **File > Save As** with **File Format** set to **PDF**.

### No Excel? Use Numbers

1. Drag the Excel file onto the **Numbers** icon ([Apple](https://support.apple.com/guide/numbers/import-an-excel-or-text-file-tan9f3c54bdc/mac)).
2. Choose **File > Export To > PDF**.
3. Pick **Fit each sheet to a single page** or a page layout, and an image quality ([Apple](https://support.apple.com/guide/numbers/export-to-excel-or-another-file-format-tan3b922d4ad/mac)).

## No Office at all: one drag for all three

Drag the files, press ⇧ Shift and let go on PDF. That's how it works in YummyOrange, a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac, takes about 7 MB and runs entirely on your Mac. It uploads nothing, needs no account and reads the files with its own code, so you don't need Office, Pages, Keynote or Numbers.

1. Select Word, PowerPoint or Excel files in Finder. You can mix all three.
2. Start dragging, then press **⇧ Shift**. The Convert wheel opens under the pointer.
3. Let go on **PDF**.

**Check:** "*name*.pdf" appears beside each file, so "Orders.xlsx" gives "Orders.pdf". If that name is taken, you get "*name* 2.pdf". The originals don't change. By default the new PDFs also hang on the Clothesline under the menu bar.

![The YummyOrange Clothesline under a Mac's menu bar holds three new PDFs on pegs: Estimate.pdf with the pointer on it, Spring talk.pdf showing a 'Spring planting plan' title slide, and Orders.pdf showing a landscape table of orders.](app-still.webp)

*A Word estimate, a PowerPoint deck and an Excel sheet, converted together and hung on the Clothesline.*

We converted three sample files: a 5-slide deck, a 3-sheet order book and a Word estimate. Here's what came out.

### PowerPoint: closest to the original

- One page per slide, at the slide's own size. Our 16:9 deck gave 13.33 × 7.5 inch pages, not A4.
- Tables with their colours, pictures and the master's lines are kept. Text stays selectable.
- Hidden slides are left out: 5 slides in, 4 pages out.
- No speaker notes. Want them? Drag the deck, press **⌘ Command** and let go on **Slide Text**. You get "*name*.txt" with each slide's text and its notes.

### Excel: a clean table on every page

- Each sheet prints as a plain table with grey grid lines.
- Wide sheets turn landscape on their own. All 12 columns of our order sheet fit across the page.
- The first row repeats at the top of every page when it holds column headings.
- Each page shows the sheet name and cell range at the top, and "*file* · Page 1 of 5" at the bottom.
- Dates, euros and formula results keep their formats.
- Not printed: cell colours and charts.
- Excel's own Page Setup is ignored. Ours was set to portrait with a header; it came out landscape, without the header.
- **Hidden sheets are printed**, marked "(hidden sheet)". Our hidden supplier-price sheet landed on page 5. Delete private sheets in a copy first.

### Word: same words, new pages

- The text is laid out again on A4 or US Letter, depending on your Mac's region, with 1-inch margins.
- Page numbers are added at the bottom once it runs past one page.
- **Headers, footers and custom page sizes aren't kept.** Our A5 estimate with half-inch margins came out on A4, its header and footer gone.
- Footnotes move to the end of the document.
- Kept: fonts, colours, headings, numbered lists, pictures, tables, page breaks and clickable links.
- Need Word's exact pages? Use Word's Save As above.

Old .doc, .ppt and .xls files convert too. [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

<!-- UNIQUE INSIGHT: Measured keep-and-lose results for one Word estimate, one PowerPoint deck and one Excel workbook run through the app on 2026-12-07 (page sizes, hidden slides and sheets, headers and footers), plus a textutil run showing what Apple's text system drops from the same .docx. -->

## Online converters: limits and how long they keep files

Online converters upload your file first. Here's what their own pages said on December 7, 2026:

| Site | Free limit | When your files are deleted |
|---|---|---|
| Adobe Acrobat online | Word, RTF or TXT, up to 100 MB | "Deleted unless you sign in to save it"; no time given |
| iLovePDF | 1 file and 15 MB per task, for Word, PowerPoint or Excel | "Within 2 hours" |

*Sources: [Adobe's Word to PDF page](https://www.adobe.com/acrobat/online/word-to-pdf.html), iLovePDF's [pricing](https://www.ilovepdf.com/pricing) and [security](https://www.ilovepdf.com/help/security) pages.*

- **Private papers:** Pages, Keynote, Numbers, TextEdit and the free app convert on your Mac. Microsoft's "Best for electronic distribution" option and PowerPoint for the web use Microsoft's servers.

## Something went wrong?

- **Fonts look different:** this Mac lacks the document's fonts. In Pages, choose **Format > Font > Replace Fonts**, or make the PDF in Word on a Mac that has them.
- **A private sheet showed up:** the free app prints hidden sheets. Delete them in a copy, then convert the copy.
- **Letterhead or footer gone:** the free app doesn't keep headers or footers. Use Word's Save As.
- **Need to edit it again:** keep the Word file. Lost it? [Convert the PDF back to Word](https://yummyorange.com/blog/pdf-to-word-on-mac).

## FAQ

### How do I convert Word to PDF on a Mac without Word?

Drag it onto the Pages icon and choose **File > Export To > PDF**. Pages is free with every new Mac. Or use the free app's ⇧ Shift > PDF; the text gets new A4 or Letter pages, without headers or footers.

### How do I save a Word document as a PDF on a MacBook?

Choose **File > Save As**, set **File Format** to **PDF** and click **Export**. It's the same on a MacBook Air, a MacBook Pro or a desktop Mac.

### Why don't the links in my PDF work?

"Best for printing" may not convert links on a Mac. Save again with **Best for electronic distribution and accessibility**. In PowerPoint, use PowerPoint for the web.

### How do I convert PowerPoint to PDF with notes on a Mac?

Open the deck in Keynote, choose **File > Export To > PDF** and tick presenter notes. PowerPoint for Mac can't put notes or handouts in a PDF.

### How do I fit an Excel sheet on one PDF page?

In **Page Setup**, choose **Fit to** 1 page wide by 1 tall, then save as PDF. In Numbers, pick **Fit each sheet to a single page** when you export.

### Is it safe to convert Word to PDF online?

They upload your file. Adobe deletes it unless you sign in to save it; iLovePDF deletes it within 2 hours. Convert contracts and payslips on your Mac.

## Next steps

- [Merge the PDFs into one](https://yummyorange.com/blog/merge-pdf-on-mac) to send a single file.
- [Sign the PDF](https://yummyorange.com/blog/sign-pdf-on-mac) before you send it back.
- [Password protect the PDF](https://yummyorange.com/blog/password-protect-pdf-on-mac) if it holds private details.
- [Shrink it under 1 MB](https://yummyorange.com/blog/compress-pdf-to-1mb-on-mac) for an upload form.

*Steps follow Microsoft's Word, PowerPoint and Excel for Mac help and Apple's Pages, Keynote, Numbers, TextEdit and Mac User Guides, as of December 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude), and every YummyOrange claim was checked against the app's own code before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
