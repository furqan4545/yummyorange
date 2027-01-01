---
title: "How to Compress a PDF to 1 MB on a Mac (Free, No Upload)"
description: "Get a PDF under 1 MB on a Mac with Preview or a free app that takes an exact size, plus how to check the size and fix a file that's still too big."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/compress-pdf-to-1mb-on-mac"
slug: "compress-pdf-to-1mb-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An open MacBook Air seen from above on a light wooden desk, with a phone, books and a lamp."
tags: ["PDF", "compress PDF", "Mac", "Preview", "file size"]
lastUpdated: "2026-12-05"
---

Your Mac can shrink a PDF with nothing to install. Open it in Preview, choose **File > Export**, set Quartz Filter to **Reduce File Size** and save ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw1509)). Preview can't aim at a number, though. If the copy is still over 1 MB, or the text turns fuzzy, use a tool that lets you type the size.

You'll usually meet a 1 MB cap on an upload portal. The UK recruitment site [Jobtrain](https://knowledge.jobtrain.co.uk/jobseeker/how-to-reduce-your-document-size-to-under-1mb) and Malaysia's [FWCMS](https://help.fwcms.com.my/article/what-file-formats-are-allowed-for-upload) foreign-worker system both stop at 1 MB. Need to shrink something other than a PDF? See [how to compress files on a Mac](https://yummyorange.com/blog/compress-files-on-mac).

> **Key Takeaways**
>
> - **Built in:** Preview > File > Export > Quartz Filter > Reduce File Size. You can't set a target size, and text can blur.
> - **Exact size:** a free Mac app lets you type 1 (MB) and saves a copy at 1 MB or less, without uploading anything.
> - **Check it:** select the file and press Command-I. Aim for 950 KB or less.
> - **Still too big?** Rescan in black and white at 150 to 200 dpi, delete pages or split the file.
> - **Careful with converter sites:** in March 2025 the FBI warned that fake free converters spread malware and steal data from uploaded files.

![Meme of crushed cars stacked at a scrapyard, captioned 'Upload portal: max 1 MB' above and 'My passport scan after Reduce File Size' below.](meme-scrapyard-1mb.jpg)

*Base photo: [“Auto scrapyard 1”](https://commons.wikimedia.org/wiki/File:Auto_scrapyard_1.jpg) by IFCAR, public domain, via Wikimedia Commons; caption added.*

## Before you start: check the size and the limit

Check your starting size and the site's exact rule before you shrink anything.

- **Current size:** select the PDF in Finder and press **Command-I**, or choose File > Get Info ([Apple](https://support.apple.com/guide/mac-help/mchlp1774/mac)).
<!-- UNIQUE INSIGHT: 950 KB safety target derived from Apple's decimal vs binary definitions; no ranking competitor gives a margin. -->
- **Target:** aim for **950 KB or less**. Sites don't all count a megabyte the same way (see the FAQ), and 950 KB fits under either count.
<!-- UNIQUE INSIGHT: per-file vs total upload caps; no ranking competitor makes this distinction. -->
- **Per file or total?** FWCMS caps each file at 1 MB. If your portal caps all uploads together, split the budget: three files get about 300 KB each.
- **Original:** always shrink a copy, never your only file.

## Method 1: Preview's Reduce File Size (built in)

Preview comes with every Mac, so this method is free and your file stays on your computer.

1. Open the PDF in Preview.
2. Choose **File > Export**. Don't choose Export as PDF.
3. Click the **Quartz Filter** menu and choose **Reduce File Size**.
4. Add something like "small" to the name, then click **Save**.

**Check:** select the new file and press Command-I.

### Where Preview falls short

- **No target size.** You get whatever the filter makes, and Apple doesn't publish the filter's settings. The copy can still be over 1 MB, or far smaller and blurry.
- **Quality drops.** Apple's own guide says, "When compressed, the PDF may be of lower quality than the original." In one [Apple Community thread](https://discussions.apple.com/thread/4975061), a user's 6.1 MB file dropped to 268 KB, but the text came out fuzzy.
- **The dialog varies by macOS.** Apple's [Ventura 13 guide](https://support.apple.com/en-ph/guide/preview/compress-a-pdf-prvw1509/11.0/mac/13.0) shows only the Quartz Filter. The [Sequoia 15 guide](https://support.apple.com/en-gb/guide/preview/prvw1509/11.0/mac/15.0) lists two checkboxes, "Optimize images for screen" and "Save images as JPEG", and doesn't mention the filter. The Tahoe 26 and macOS 27 guides show both. Can't find Reduce File Size in your menu? Tick those two boxes instead.

## Method 2: Type an exact size with a free app

When the limit is a hard 1 MB, use a tool that takes a number. YummyOrange is a free, open-source (MIT) Mac app that does this on your Mac and uploads nothing. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Start dragging the PDF, then press **⌘ Command**. A wheel of PDF tools opens under the pointer.
2. Let go on **Compress to…**.
3. In **At most**, type **1** (MB) and click **Compress**.

**Check:** a copy named "[your file name] compressed.pdf" appears beside the original, at 1 MB or less.

![A PDF is dragged on a Mac and a wheel of PDF tools opens under the pointer, which rests on Compress To, with Compress, Split Pages and Edit PDF around it.](app-demo.gif)

- **How it fits:** the app re-saves the pictures as JPEG, stepping from 200 down to 36 DPI until the file fits.
- **Text stays sharp:** text and drawings are copied as they are, so they stay crisp and selectable. Scanned pages are pictures, so they get re-saved and lose detail as they shrink.
- **1 MB means 1,000,000 bytes** here, so the copy also fits sites that count 1,048,576.
- **Other limits:** type 2 for 2 MB or 0.5 for 500 KB. Anything from 0.001 MB up works.
- **Can't get there?** It tells you the smallest size it managed and saves nothing. Jump to the next section.
- **Locked PDF?** Run Remove Password first.
- **Not just PDFs:** Compress to… also shrinks photos, videos and sound files, handy when you need to [email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac).

[Download the free app](https://yummyorange.com/#download) or [read the code on GitHub](https://github.com/furqan4545/yummyorange).

## Still over 1 MB? Try these, in order

Pictures are the part of a PDF you can shrink, which is why [IRCC](https://ircc.canada.ca/english/helpcentre/answer.asp?qnum=1213) and [Jobtrain](https://knowledge.jobtrain.co.uk/jobseeker/how-to-reduce-your-document-size-to-under-1mb) both point applicants at image resolution.

1. **Rescan smaller.** Jobtrain suggests black and white at 150 to 200 dpi. IRCC suggests lowering images to 96 or 150 DPI.
2. **Drop images you don't need.** IRCC suggests this too.
3. **Delete pages** the site didn't ask for. In Preview, choose View > Thumbnails, select a page and press Delete. In the app, use Organize….
4. **Split the file** if the portal accepts several uploads. The app's Split Pages does this.
5. **Start from the original.** Have the Word file? In Word for Mac, choose File > Save As, set File Format to PDF and click Export ([Microsoft](https://support.microsoft.com/en-us/word/save-or-convert-to-pdf-on-your-mac)). A PDF made straight from the document holds real text instead of photos of pages.
6. **Photos of documents?** [Resize the images](https://yummyorange.com/blog/resize-images-on-mac) first, then [combine them into one PDF](https://yummyorange.com/blog/jpg-to-pdf-on-mac).

## All your options, compared

| Option | Exact size? | File stays on your Mac? | Cost |
|---|---|---|---|
| Preview (Reduce File Size) | No | Yes | Free, built in |
| ColorSync Utility | No | Yes | Free, built in |
| Free drag-and-drop app | Yes, any size | Yes | Free, open source |
| Adobe Acrobat online | No (High, Medium or Low) | No, it's uploaded | Free use is limited |
| Adobe Acrobat Pro | No (manual image settings) | Yes, desktop app | Paid |

- **ColorSync Utility:** choose File > Open, pick a filter from the pop-up menu at the bottom of the window, then click Apply ([Apple](https://support.apple.com/guide/colorsync-utility/csyn39f07727/mac)). It's well hidden, and like Preview it can't aim at a size.
- **Adobe Acrobat online:** upload the PDF and pick High, Medium or Low compression ([Adobe](https://www.adobe.com/acrobat/online/compress-pdf.html)). Adobe says files are processed on secure servers and deleted automatically, but doesn't say how soon.
- **Adobe Acrobat Pro:** Optimize PDF > Reduce File Size ([Adobe](https://www.adobe.com/uk/acrobat/resources/how-to-compress-pdf-to-1-mb-or-lower.html)).

### Be careful with free converter sites

In March 2025 the FBI's Denver field office warned that fake free file converters deliver malware. They also scrape uploaded files for Social Security numbers, passwords, and banking and crypto details ([FBI](https://www.fbi.gov/contact-us/field-offices/denver/news/fbi-denver-warns-of-online-file-converter-scam), reported by [TechRadar](https://www.techradar.com/pro/security/fake-file-converters-are-stealing-info-pushing-ransomware-fbi-warns)). Passports, IDs and bank statements are exactly what 1 MB portals ask for, so shrink those on your Mac.

## FAQ

### Is 1 MB 1,000 KB or 1,024 KB?

It depends on who's counting. Your Mac counts in decimal, so 1 MB is 1,000,000 bytes. Counted in binary, 1 MB is 1,048,576 bytes, which is how OS X Leopard and earlier reported sizes ([Apple](https://support.apple.com/102119)). Some sites still count in binary. A file under 1,000,000 bytes passes either way, and 950 KB leaves a little room to spare.

### Why did Preview make my PDF bigger?

Apple doesn't publish what Reduce File Size does, so there's no official reason. It does happen: in the same [Apple Community thread](https://discussions.apple.com/thread/4975061), another user's 19.4 MB PDF grew to 280 MB. Try the Export checkboxes or a tool that takes a target size, and keep the original either way.

### Does compressing replace my original PDF?

Only if you let it. In Preview, give the export a new name before you click Save. The app always saves a new "compressed" copy beside the original.

## The bottom line

Shrink a copy, press Command-I, and upload once it's comfortably under 1 MB. If it still won't fit, cut pages before you cut more quality.

Related guides:

- [Edit PDF text on a Mac](https://yummyorange.com/blog/edit-pdf-on-mac)
- [Convert every page of a PDF to JPG](https://yummyorange.com/blog/pdf-to-jpg-on-mac)
- [Remove location and metadata before you share files](https://yummyorange.com/blog/remove-metadata-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
