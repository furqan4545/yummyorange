---
title: "How to Merge PDF Files on a Mac (Free, No Upload)"
description: "Merge PDF files on a Mac for free with Preview or Finder, with nothing uploaded. Plus fixes for pages in the wrong place and online mergers' limits."
date: "2026-12-06"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/merge-pdf-on-mac"
slug: "merge-pdf-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A MacBook Pro sits open on a wooden desk beside a notebook, a pencil and a ruler."
tags: ["merge PDF", "PDF", "Mac", "Preview", "Finder"]
lastUpdated: "2026-12-06"
---

To merge PDF files on a Mac, open one PDF in Preview, choose **View > Thumbnails** and drag the other PDF from Finder into the sidebar ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw43696/mac)). Preview saves changes automatically, so choose **File > Duplicate** first and work in the copy. You don't need to install or upload anything.

These steps are for macOS Golden Gate (27). Apple's guides show the same menus on Tahoe (26) and Sequoia (15). Combining photos rather than PDFs? See [how to turn JPGs into one PDF](https://yummyorange.com/blog/jpg-to-pdf-on-mac).

> **Key Takeaways**
>
> - **Built in:** Preview merges PDFs on macOS Golden Gate (27), Tahoe and Sequoia. Choose View > Thumbnails, then drag another PDF from Finder into the sidebar.
> - **Keep the original safe:** Preview saves changes automatically, so choose File > Duplicate first.
> - **Edit > Insert > Page from File** puts the new pages after the page you selected. Click the last thumbnail to add them at the end.
> - **Fastest:** in Finder, Command-click the PDFs in order, Control-click and choose Quick Actions > Create PDF.
> - **Online mergers upload your files.** Smallpdf says it deletes them after an hour and iLovePDF within 2 hours. Adobe doesn't say how soon.

## Which way should you merge PDFs?

All four methods are free and run on your Mac. Pick by what you need to control.

| Method | Best for | Page order | Result |
|---|---|---|---|
| Preview sidebar | Whole PDFs or just some pages | Drop where you want, drag to fix | Saved into the open PDF: duplicate first |
| Preview Edit > Insert | Adding a file from a menu | After the selected page | Saved into the open PDF: duplicate first |
| Finder Create PDF | Speed, no app to open | The order you select the files | A new PDF |
| Free drag-and-drop app | Many PDFs, or PDFs plus photos | The order you drag; fix in Organize… | A new PDF, originals unchanged |

## Method 1: Drag PDFs into Preview's sidebar

Preview combines PDFs when you drag one into another's thumbnail sidebar ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw43696/mac)).

1. Open the first PDF in Preview.
2. Choose **File > Duplicate** and work in the copy. Apple suggests making a copy before you combine.
3. Choose **View > Thumbnails** to show the page sidebar.
4. **Drag the other PDF from Finder into the sidebar.** Drop it between two thumbnails, or after the last one.
5. Drag thumbnails to fix the order, then choose **File > Save** and name the merged PDF.

**Check:** scroll the sidebar. Every page should be there, in order.

- **More than two PDFs?** Repeat step 4 for each one.
- **Only some pages?** Duplicate both PDFs, choose View > Thumbnails in each and drag thumbnails from one sidebar to the other. Command-click to select pages that aren't next to each other.

## Method 2: Edit > Insert > Page from File

Preview's Insert command adds a whole PDF from a menu instead of a drag. Watch where the pages land: Apple says "The new page is inserted after the current page" ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw11793/mac)).

1. Open the first PDF in Preview, choose **File > Duplicate**, then **View > Thumbnails**.
2. **Click the last thumbnail** to add the new pages at the end. To put them in the middle, click the page that should come just before them.
3. Choose **Edit > Insert > Page from File**.
4. Choose the PDF to add.
5. Choose **File > Save** and name the merged PDF.

**Check:** the added pages start right after the thumbnail you clicked.

![Edvard Munch's The Scream, a figure on a bridge holding its face in its hands, captioned 'Edit > Insert > Page from File' above and 'Preview put all 40 pages after page 1' below.](meme-scream-insert.jpg)

*Base image: [“The Scream”](https://commons.wikimedia.org/wiki/File:Edvard_Munch,_1893,_The_Scream,_oil,_tempera_and_pastel_on_cardboard,_91_x_73_cm,_National_Gallery_of_Norway.jpg) by Edvard Munch, 1893, public domain, via Wikimedia Commons; caption added.*

<!-- UNIQUE INSIGHT: Apple's rule that Insert adds pages after the selected page, plus the last-thumbnail fix. The research packet found no ranking guide that explains where inserted pages land or how to fix them. -->

## Method 3: Finder's Create PDF (fastest)

Finder merges the selected files into a new PDF without opening an app. Apple says "The files appear in the PDF in the same order that you select them" ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/mchl21ac2368/mac)).

1. Open the folder with your PDFs.
2. **Command-click each PDF in the order you want them.** The order you click them sets the page order, not the order Finder lists them in.
3. Control-click (or right-click) one of the selected files.
4. Choose **Quick Actions > Create PDF**.

**Check:** a new PDF appears, named after the first file you selected. Open it and page through.

- **Or use the Preview pane:** select the files and click **Create PDF** at the bottom of Finder's Preview pane. Pane hidden? Choose **View > Show Preview**.
- **Whole files only:** to pick single pages, use Method 1.

## Method 4: Merge PDFs with a free drag-and-drop app

Drag the PDFs, press ⌘ Command and let go on Merge PDF. That's how it works in YummyOrange, a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac, takes about 7 MB and runs entirely on your Mac. It uploads nothing and needs no account.

1. Select two or more PDFs in Finder.
2. Start dragging them, then press **⌘ Command**. A wheel of actions opens under the pointer.
3. Let go on **Merge PDF**. For PDFs, it's the first action on the wheel, and it only shows when you drag two or more files.

**Check:** "*first file's name* merged.pdf" appears beside the first file. The originals don't change.

![The Organize… window on a Mac shows three merged PDF pages side by side, an estimate, an invoice and a planting plan, with Add…, Left, Right, Duplicate, Delete, Undo and Save buttons.](app-still.webp)

*Organize… after merging three PDFs. Drag pages into order, rotate, duplicate or delete them, then click Save.*

- **Page order:** files join in the order they're dragged, so page through the result. To change the order, drag the merged PDF, press ⌘ Command and let go on **Organize…**. Saving writes "*name* organized.pdf" and never overwrites a file.
- **Merge and reorder in one go:** drag all the PDFs onto Organize… instead. It combines them first.
- **Photos too:** mix in JPG, PNG, HEIC or other pictures. Each one becomes a page, A4 or US Letter depending on your Mac's region, and the file is named "*name* combined.pdf".
- **Links and bookmarks:** links inside each PDF keep pointing at their own pages. If any PDF has bookmarks, the merged PDF gets one bookmark per file, named after that file, with the file's own bookmarks under it.
- **No file limit:** it merges every file you drag.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Something went wrong?

- **Inserted pages landed after page 1:** Edit > Insert adds pages after the selected thumbnail. Drag the thumbnails into place (Apple: "Drag thumbnails to reorder them"). Next time, click the last thumbnail first.
- **Finder's PDF is out of order:** Create PDF follows the order you selected the files. Delete the new PDF and Command-click the files again, in page order.
- **Your original PDF changed:** Preview saves automatically. Next time, choose File > Duplicate first, or use Finder or the free app, which both make a new file.
- **A PDF is password-protected:** you need its password. The free app refuses a locked PDF and says it "is password-protected. Use Remove Password first." Drag it, press ⌘ Command, let go on **Remove Password**, type the password, then merge the unlocked copy. Only unlock files you're allowed to. To lock the merged file again, see [password protect a PDF on a Mac](https://yummyorange.com/blog/password-protect-pdf-on-mac).
- **Bookmarks missing:** Apple's Preview guide doesn't say whether combining keeps bookmarks. Open the merged PDF, choose **View > Bookmarks** and check before you delete the originals.

## Online PDF mergers: free limits and how long they keep your files

Adobe, Smallpdf and iLovePDF merge PDFs for free in a browser, but they upload your files to their servers first. Here's what their own pages said on December 6, 2026:

| Site | Free limit | When your files are deleted |
|---|---|---|
| Adobe Acrobat online | 100 files, 500 pages each, 1,500 pages merged. Sign in to reorder pages | "Unless you sign in and save them"; no time given |
| Smallpdf | Up to 2 "conversions" a day; it doesn't say whether a merge counts | After 1 hour |
| iLovePDF | 25 files and 100 MB per task | Within 2 hours |

*Sources: [Adobe's merge page](https://www.adobe.com/acrobat/online/merge-pdf.html), Smallpdf's [merge](https://smallpdf.com/merge-pdf) and [support](https://smallpdf.com/support) pages, iLovePDF's [pricing](https://www.ilovepdf.com/pricing) and [security](https://www.ilovepdf.com/help/security) pages.*

<!-- UNIQUE INSIGHT: Side-by-side free limits and file-deletion times taken from each merger's own pages on 2026-12-06. The research packet found no ranking guide that compares how long these sites keep uploaded files. -->

- **Locked PDFs:** Adobe says "Files without the correct password will not be included."
- **Private papers:** Methods 1 to 4 merge on your Mac and upload nothing.

## Merged PDF too big to email?

Shrink a copy in Preview ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw1509/mac)):

1. Open the merged PDF in Preview.
2. Choose **File > Export**.
3. Set **Quartz Filter** to **Reduce File Size**.
4. Save it under a new name.

**Check:** zoom in on a page. Apple warns the result "may be of lower quality than the original."

- **Need an exact size, like 1 MB?** See [compress a PDF to 1 MB on a Mac](https://yummyorange.com/blog/compress-pdf-to-1mb-on-mac). The free app's **Compress to…** takes a size in MB.

## FAQ

### How do I merge two PDFs on a Mac?

Open one in Preview, choose **File > Duplicate**, then **View > Thumbnails**, drag the other PDF from Finder into the sidebar and save. Or select both in Finder, Control-click and choose **Quick Actions > Create PDF**. The steps are the same on a MacBook Air, a MacBook Pro or a desktop Mac.

### Can I combine PDF files on a Mac for free?

Yes. Preview and Finder come with macOS, and the drag-and-drop app is free and open source. None of them upload your PDFs. Online mergers are free too, within the limits in the table above.

### Does merging change my original PDFs?

In Preview, yes: it saves changes automatically, so choose File > Duplicate first. Finder's Create PDF and the free app write a new file instead.

### Can I merge PDFs and photos into one PDF?

Yes, in the free app. Drag PDFs and pictures together and let go on Merge PDF, and each picture becomes a page. Only photos? See [how to turn JPGs into one PDF on a Mac](https://yummyorange.com/blog/jpg-to-pdf-on-mac).

### Do bookmarks survive when you merge PDFs?

Apple's Preview guide doesn't say, so check the merged file with **View > Bookmarks** before you delete the originals. In the free app, the merged PDF gets one bookmark per file, named after that file, with the file's own bookmarks under it.

### How many PDFs can I merge at once?

Adobe's free merger takes up to 100 files, and iLovePDF's free plan takes 25 files per task. The free app has no set limit and merges every file you drag. Apple's guides don't give a limit for Preview or Finder.

## Next steps

- [Edit the text](https://yummyorange.com/blog/edit-pdf-on-mac) in the merged PDF.
- [Password protect the PDF](https://yummyorange.com/blog/password-protect-pdf-on-mac) before you send it.
- [Turn every page into a JPG](https://yummyorange.com/blog/pdf-to-jpg-on-mac) when someone needs images instead.

*Steps follow Apple's Preview and Mac User Guides for macOS Golden Gate (27), as of December 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).