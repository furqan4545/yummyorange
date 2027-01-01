---
title: "Split a PDF on Mac for Free: Extract or Delete Pages"
description: "Split a PDF on a Mac for free: drag pages out of Preview, print a page range to PDF, delete pages or save every page as its own file. No upload."
date: "2026-12-07"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/split-pdf-on-mac"
slug: "split-pdf-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "Two stacks of paper files in pink and beige folders stand side by side on a white cabinet shelf, one pile split off from the other."
tags: ["split PDF", "extract PDF pages", "delete PDF pages", "Preview", "Mac"]
lastUpdated: "2026-12-07"
---

To split a PDF on a Mac, open it in Preview, choose **View > Thumbnails**, select the pages you want and drag them to the desktop. Apple's Preview guide says this creates a new PDF ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw11793/mac)). Nothing is uploaded and there's nothing to install.

These steps are for macOS Golden Gate (27). Apple's Preview guide shows the same steps on Tahoe (26) and Sequoia (15). Want a page range, every page as its own file, or a PDF with some pages removed? Pick a way from the table below.

> **Key Takeaways**
>
> - **A few pages:** in Preview, choose View > Thumbnails and drag the pages to the desktop. You get a new PDF.
> - **A page range:** choose File > Print, set the pages (say 1 to 10), then PDF > Save as PDF. Repeat for each part.
> - **Delete pages:** select them in Preview's sidebar and press Delete. Preview saves changes automatically, so choose File > Duplicate first.
> - **Every page as its own PDF:** a free drag-and-drop app's Split Pages puts one PDF per page in a new folder.
> - **Online splitters upload your file.** iLovePDF says it deletes files within 2 hours, Smallpdf after one hour. Adobe asks you to sign in.

## Which way should you split your PDF?

All five run on your Mac and are free. Pick by the result you want.

| You want | Best way | You get |
|---|---|---|
| A few pages as a new PDF | Preview: drag thumbnails to the desktop | A new PDF on the desktop |
| Pages 1 to 10, then 11 to 20 | Preview: Print > Save as PDF, once per range | One new PDF per range |
| The same PDF minus some pages | Preview: delete pages (in a duplicate), or the free app's Organize… | Preview: your edited copy. App: "*name* organized.pdf" |
| Every page as its own PDF | The free app's Split Pages | A "*name* pages" folder |
| Every 5 pages, by size or by bookmarks | PDFsam Basic (free, open source) | Many PDFs |

## Method 1: Drag pages out of Preview (fastest)

Preview makes a new PDF when you drag pages from its sidebar to the desktop. Apple: "You can also create a new PDF by dragging thumbnails from a PDF sidebar to the desktop" ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw11793/mac)).

1. Open the PDF in Preview.
2. Choose **View > Thumbnails**.
3. Click the first page you want. **Command-click** to add more. Apple's print guide picks pages the same way ([Apple](https://support.apple.com/guide/preview/prvw15175/mac)).
4. **Drag the selected thumbnails to the desktop.**

**Check:** a new PDF appears on the desktop. Open it, page through it and give it a proper name.

- **Putting split files back together later?** See [how to merge PDFs on a Mac](https://yummyorange.com/blog/merge-pdf-on-mac).

## Method 2: Split by page range with Print > Save as PDF

The Print dialog takes a page range, and Save as PDF writes just those pages to a new file. Apple's print guide: "Specify printing all pages or a range of pages" ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/prtct002/mac)).

1. Open the PDF in Preview and choose **File > Print**.
2. Under **Pages**, enter a range, for example 1 to 10. For one page, type the same number in both boxes.
3. Click the **PDF** pop-up menu and choose **Save as PDF** ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/mchlp1531/mac)).
4. Name the file and click **Save**.
5. Repeat for the next range, 11 to 20 and so on.

**Check:** open each new PDF. Its first and last pages should match the range you typed.

- **Pages that aren't in a row?** Command-click their thumbnails first, then choose **Selection** in the Print dialog. Apple: "To print only selected thumbnails: Select Selection in Preview" ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw15175/mac)).
- **Split into two files:** do it twice, once per half.

<!-- UNIQUE INSIGHT: Apple's guides never call this "splitting", but Print settings' page range plus Save as PDF is the built-in way to split by a typed page range. Checked on Apple's macOS 27 pages on 2026-12-07. -->

## Method 3: Delete pages in Preview

Deleting the pages you don't need is the other way to pull pages out of a PDF ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw11793/mac)).

1. Open the PDF in Preview and choose **File > Duplicate**. Apple warns: "Changes you make to a Preview document are saved automatically" ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw43696/mac)).
2. In the copy, choose **View > Thumbnails** (or View > Contact Sheet).
3. Select the pages to delete. Command-click to pick several.
4. Press **Delete**, or choose **Edit > Delete**.
5. Choose **File > Save** and name the copy.

**Check:** the sidebar shows fewer pages, and the original PDF still has all of them.

- **Highlights and notes:** Apple says "all the annotations on the page are removed as well" when you delete a page.
- **Forgot to duplicate?** Choose **File > Revert To > Browse All Versions**, pick an older version and click **Restore** ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/mh40710/mac)).

![Caravaggio's Boy Bitten by a Lizard, a curly-haired boy with a flower behind his ear pulling his hand back in shock from a vase of flowers, captioned 'Deleted 11 pages to keep one' above and 'Preview already saved over the original' below.](meme-lizard.jpg)

*Base image: [“Boy Bitten by a Lizard”](https://commons.wikimedia.org/wiki/File:Boy_Bitten_by_a_Lizard-Caravaggio_(National_Gallery_London).jpg) by Caravaggio, about 1593–1594, public domain, via Wikimedia Commons; caption added.*

## Method 4: Every page as its own PDF with a free app

Drag the PDF, press ⌘ Command and let go on Split Pages. That's how it works in YummyOrange, a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac, takes about 7 MB and runs entirely on your Mac. It uploads nothing and needs no account.

**Save every page as a separate PDF:**

1. Select the PDF in Finder.
2. Start dragging it, then press **⌘ Command**. A wheel of tools opens under the pointer.
3. Let go on **Split Pages**.

**Check:** a folder named "*name* pages" appears next to the PDF, holding "*name* page 1.pdf", "*name* page 2.pdf" and so on. We ran it on a 6-page PDF and got 6 one-page PDFs. The original doesn't change.

- **10 pages or more:** the numbers get a leading zero (page 01, page 02), so Finder lists them in order.
- **Several PDFs:** drag them together. Each one gets its own folder.
- **Run it twice:** you get "*name* pages 2". The first folder isn't touched.
- **A one-page PDF** is refused: it "has only one page."

**Keep only the pages you want (Organize…):**

1. Drag the PDF, press **⌘ Command** and let go on **Organize…**. A window shows every page.
2. Click a page you don't want, then click **Delete** (or press the Delete key). Repeat for each one. **Undo** brings a page back.
3. Click **Save**.

**Check:** "*name* organized.pdf" appears next to the PDF. The original keeps every page, and a second save never overwrites the first: it's named "*name* organized 2.pdf".

![The Organize… window in YummyOrange shows a six-page garden project PDF, a green cover, an estimate, a planting plan, a schedule, an invoice and a care guide, with pages 3 and 4 selected, the status line reading 6 pages, 2 selected, and Add…, Left, Right, Duplicate, Delete, Undo, Cancel and Save buttons.](app-still.webp)

*Organize… with the planting plan and schedule selected. Click Delete, then Save, and "name organized.pdf" keeps the other four pages.*

- **Two parts, like pages 1 to 3 and 4 to 6:** run Organize… twice on the original. Delete pages 4 to 6 and save, then delete pages 1 to 3 and save.
- **No split by range, size or every few pages:** the app doesn't have those. Use Method 2 or Method 5.
- **Bookmarks** follow their pages. Bookmarks that pointed at a deleted page are dropped.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 5: PDFsam Basic for every few pages, by size or by bookmarks

PDFsam Basic is a free, open-source desktop app (AGPL licence) for Mac, Windows and Linux. Its own page says it splits ([PDFsam](https://pdfsam.org/pdfsam-basic/)):

- after every page, or after every even or odd page
- at the page numbers you give, or every *n* pages
- into files of a given size ("roughly")
- at the bookmarks of a level you pick

It needs macOS 11 Big Sur or later and has an Apple silicon download ([PDFsam download page](https://pdfsam.org/download-pdfsam-basic/)). Its site says files never leave your computer. We haven't tested it.

## Online PDF splitters: free limits and how long they keep your file

Adobe, iLovePDF and Smallpdf split PDFs in a browser, but they upload your file first. Their own pages said this on December 7, 2026:

| Site | Free limit | When your file is deleted |
|---|---|---|
| Adobe Acrobat online | Up to 20 files from one PDF (19 divider lines), 1,500 pages, 1 GB. You must sign in | "Deleted unless you sign in to save it"; no time given |
| iLovePDF | 1 file and 100 MB per task | Within 2 hours |
| Smallpdf | Up to 2 "conversions" a day on a free account | After one hour |

*Sources: [Adobe's split page](https://www.adobe.com/acrobat/online/split-pdf.html), iLovePDF's [pricing](https://www.ilovepdf.com/pricing) and [security](https://www.ilovepdf.com/help/security) pages, Smallpdf's [split](https://smallpdf.com/split-pdf) and [support](https://smallpdf.com/support) pages.*

- **Private papers** like contracts or bank statements: Methods 1 to 5 split on your Mac and upload nothing.

## Something went wrong?

- **Your original lost pages or notes:** Preview saved the change. Choose File > Revert To > Browse All Versions and restore the older version. Next time, duplicate first, or use a method that makes a new file.
- **The PDF is password-protected:** you need its password. The free app refuses it and says it "is password-protected. Use Remove Password first." Drag it, press ⌘ Command, let go on **Remove Password** and type the password. Only unlock files you're allowed to. More in [password protect a PDF on a Mac](https://yummyorange.com/blog/password-protect-pdf-on-mac).
- **The split files are still too big to upload:** see [compress a PDF to 1 MB on a Mac](https://yummyorange.com/blog/compress-pdf-to-1mb-on-mac).
- **Pages are in the wrong order:** drag the thumbnails in Preview's sidebar (Apple: "drag the pages to their new location"), or drag them in Organize… and save.

## FAQ

### How do I split a PDF into separate pages on a Mac?

For a few pages, drag their thumbnails from Preview's sidebar to the desktop. For every page as its own file, Apple's Preview guide lists no one-step way, so use the free app's Split Pages.

### How do I extract pages from a PDF on a Mac?

Open it in Preview, choose View > Thumbnails, Command-click the pages and drag them to the desktop. Or choose File > Print, enter the page range and choose PDF > Save as PDF. Both make a new file.

### How do I delete pages from a PDF on a Mac?

In Preview, choose File > Duplicate, then View > Thumbnails, select the pages and press Delete. In the free app, open the PDF in Organize…, delete the pages and click Save to get "*name* organized.pdf".

### How do I split a PDF into two files?

Use Preview's File > Print twice: once with the first range, once with the second, choosing PDF > Save as PDF each time. In the free app, run Organize… twice, deleting a different half each time.

### Can I split a PDF without Adobe Acrobat?

Yes. Preview comes with every Mac, and the free app and PDFsam Basic don't need Adobe. Adobe's free online splitter asks you to sign in.

### Is there a free PDF splitter for Mac?

Yes: Preview is built in, YummyOrange is free and open source (MIT), and PDFsam Basic is free and open source (AGPL). Only PDFsam Basic splits by size or every few pages.

## Next steps

- [Merge PDF files](https://yummyorange.com/blog/merge-pdf-on-mac) back into one.
- [Sign the PDF](https://yummyorange.com/blog/sign-pdf-on-mac) before you send the pages.
- [Turn each page into a JPG](https://yummyorange.com/blog/pdf-to-jpg-on-mac) when someone needs images.

*Steps follow Apple's Preview and Mac User Guides for macOS Golden Gate (27), as of December 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude), and the app's Split Pages and Organize… were run on a sample PDF before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
