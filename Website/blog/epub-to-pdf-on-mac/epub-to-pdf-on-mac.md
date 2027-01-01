---
title: "How to Convert EPUB to PDF on a Mac: 4 Free Ways"
description: "Convert EPUB to PDF on a Mac for free with a drag-and-drop app, calibre, Print to PDF or pandoc, plus page size, DRM and online-converter privacy."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/epub-to-pdf-on-mac"
slug: "epub-to-pdf-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "E-book readers from several generations lined up side by side, ending with an iPad."
tags: ["EPUB", "PDF", "Mac", "ebooks", "calibre"]
lastUpdated: "2026-12-05"
---

To convert EPUB to PDF on a Mac for free, use **calibre** or a **drag-and-drop converter app**. Both run on your Mac, so the book is never uploaded. Don't plan on Apple Books: its Mac guide has no topic on printing or exporting books ([Apple Books User Guide](https://support.apple.com/guide/books/welcome/mac)).

Converting other file types too? See [how to convert files on a Mac](https://yummyorange.com/blog/convert-files-on-mac).

> **Key Takeaways**
>
> - **Fewest steps:** drag the .epub, press ⇧ Shift, let go on PDF (free app; macOS 13+, Apple silicon).
> - **Most settings:** calibre (free; macOS 14+). Pages default to U.S. Letter, so switch to A4 if that's your paper.
> - **Built in, sometimes:** File > Print > PDF > Save as PDF, if an app on your Mac can open and print the EPUB.
> - **DRM blocks conversion,** and most purchased EPUBs have it.
> - **Online converters upload your book.** Zamzar keeps files up to 7 days without an account.
> - **Keep the original EPUB.** PDF is hard to convert back from.

## Which method should you use?

All four methods are free, and none uploads your book.

| Method | Cost | Mac needs | Uploads the book? | Best for |
|---|---|---|---|---|
| 1. Drag-and-drop app | Free, open source | macOS 13+, Apple silicon | No | Fewest steps, several books at once |
| 2. calibre | Free, open source | macOS 14+ (7.26 for older) | No | Page size, margins, page numbers |
| 3. Print to PDF | Built in | An app that can open and print the EPUB | No | Adding a password |
| 4. pandoc | Free, open source | Terminal, plus LaTeX or WeasyPrint | No | Scripts |
| Online converters | Varies | A browser | **Yes** | Books you're happy to upload |

Comparing tools for other formats? See [the best free file converters for Mac](https://yummyorange.com/blog/best-free-file-converter-for-mac).

## Before you start

- **Is it an EPUB?** Files ending in .acsm, .azw or .odm aren't. Apple says those open only in their associated third-party app ([Apple](https://support.apple.com/guide/books/import-books-audiobooks-or-pdfs-ibkseed72068/mac)).
- **Is it DRM-free?** Most purchased EPUBs have DRM, which blocks conversion ([calibre FAQ](https://manual.calibre-ebook.com/faq.html)). Many free and indie books are DRM-free.
- **Letter or A4?** Pick the paper you'll print on.
- **Keep the EPUB.** An EPUB is a ZIP of web pages (HTML, CSS, SVG and images), and its text reflows to fit the screen ([W3C EPUB 3.3](https://www.w3.org/TR/epub-33/)). A PDF has fixed pages, so converting sets every page break for good.

![Rows of Russian nesting dolls, captioned 'Me: it's just a book file' and 'The EPUB: a zip of web pages, CSS and images'.](meme-dolls-epub.jpg)

*Base photo: [“Russian Dolls (4891096981)”](https://commons.wikimedia.org/wiki/File:Russian_Dolls_(4891096981).jpg) by CGP Grey, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

## Method 1: Drag, Shift, PDF (fewest steps)

YummyOrange converts an EPUB with one drag. Disclosure: we make it. It's free and open source (MIT), about 7 MB, and needs macOS 13 Ventura or later on an Apple silicon Mac.

1. Open the app from the menu bar.
2. Drag the .epub and press **⇧ Shift**. The Convert wheel opens under the pointer.
3. **Let go on PDF.**

**Check:** a PDF with the book's name appears beside the book.

![An EPUB book is dragged on a Mac and the Convert wheel opens under the pointer, which rests on PDF with DOCX, TXT, Markdown and HTML around it.](app-demo.gif)

- Pages come out A4 or Letter, whichever your region uses, with margins that suit printing.
- The book's table of contents becomes PDF bookmarks.
- The book's own fonts, pictures and styles carry over.
- The text is real: search it, copy it.
- Drag several books to convert them in one go.
- Everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 2: calibre (most settings)

calibre is a free, open-source e-book manager by Kovid Goyal ([calibre](https://calibre-ebook.com/about)). Version 9.20.0 needs macOS 14 Sonoma or later. On macOS 13 or older, install version 7.26 ([calibre for macOS](https://calibre-ebook.com/download_osx)).

1. Click **Add books** and choose the .epub.
2. Select the book in the library.
3. Click the arrow on **Convert books**, then **Convert individually**.
4. Set **Output format** (top right) to **PDF**.
5. **Open PDF output and check the page size.** It defaults to U.S. Letter. Pick A4 if that's your paper.
6. Click **OK**.

**Check:** the PDF appears in your calibre library folder, inside the author's folder.

- PDF output also sets margins, default font size, headers and footers, page numbers and a printable table of contents ([calibre manual](https://manual.calibre-ebook.com/conversion.html)).

## Method 3: Print to PDF (built in, if an app can print the book)

The Mac's Print dialog can save a PDF instead of printing ([Apple](https://support.apple.com/guide/mac-help/save-a-document-as-a-pdf-on-mac-mchlp1531/mac)). That only helps if an app on your Mac can open the EPUB and print it, so try it with your book first.

1. Open the book in an app that can print it.
2. Choose **File > Print**.
3. Click **PDF** (or its arrow), then **Save as PDF**.
4. Optional: click **Security Options** to require a password to open, copy or print the PDF.

**Check:** open the new PDF and flip through a few pages.

Already have the PDF? Here's [how to password-protect a PDF on a Mac](https://yummyorange.com/blog/password-protect-pdf-on-mac).

## Method 4: pandoc (Terminal)

pandoc reads EPUB and writes PDF through a separate PDF engine: LaTeX (`pdflatex` by default) or an HTML engine such as WeasyPrint ([pandoc manual](https://pandoc.org/MANUAL.html)). Install one before you run it.

```bash
# With LaTeX installed
pandoc book.epub -o book.pdf

# With WeasyPrint installed
pandoc book.epub --pdf-engine=weasyprint -o book.pdf
```

**Check:** `book.pdf` appears in Terminal's current folder.

## Are online EPUB to PDF converters safe?

<!-- UNIQUE INSIGHT: Retention periods for upload-based converters (Zamzar 7 and 35 days, PDF Expert 24 hours) set against local tools; none of the five top-ranking pages gives these numbers (research packet, competitive analysis). -->

They work in any browser, but the whole book goes to someone else's server, and some services keep it for days.

- **Zamzar** keeps files up to 7 days without an account, and up to 35 days after you deactivate one ([Zamzar privacy policy](https://www.zamzar.com/privacy/)).
- **PDF Expert's** Mac app does the conversion on servers, through a third-party provider. It says files are deleted within 24 hours, and warns that custom fonts may be replaced and paragraphs may reflow ([PDF Expert](https://pdfexpert.com/how-to-convert-epub-to-pdf)).
- **Methods 1 to 4** above convert on your Mac.

## FAQ

### Can Apple Books convert EPUB to PDF?

<!-- UNIQUE INSIGHT: None of the top-ranking pages covers what Apple Books can and can't do; Apple's own Books guide for Mac has no print or export topic (research packet). -->

Apple doesn't document a way. Its Books guide for Mac explains [adding EPUBs](https://support.apple.com/guide/books/import-books-audiobooks-or-pdfs-ibkseed72068/mac) (File > Import, or drag them into the library), but it has no topic on printing or exporting ([guide contents](https://support.apple.com/guide/books/welcome/mac)). Use one of the methods above.

### Can I convert EPUBs I bought?

Only DRM-free ones. DRM stops calibre from opening a book ([calibre FAQ](https://manual.calibre-ebook.com/faq.html)), PDF Expert says it can't convert DRM EPUBs, and the drag-and-drop app says so and stops.

Removing DRM yourself runs into US law. 17 U.S.C. 1201 says: "No person shall circumvent a technological measure that effectively controls access to a work protected under this title" ([Cornell LII](https://www.law.cornell.edu/uscode/text/17/1201)). The Copyright Office reviews exemptions every three years; its latest final rule is from October 2024 ([US Copyright Office](https://www.copyright.gov/1201/)).

### Can I turn the PDF back into an EPUB?

You can try, but keep the original if you can: calibre's FAQ calls PDF "a terrible format to convert from" ([calibre FAQ](https://manual.calibre-ebook.com/faq.html)). If the EPUB is gone, the drag-and-drop app can make one from a PDF, DOCX, Pages or text file: drag it, press ⇧ Shift, let go on EPUB.

### What else can an EPUB become?

In the drag-and-drop app: DOCX, TXT, Markdown or HTML, from the same Convert wheel.

![A still of the Convert wheel under a dragged EPUB book shows PDF, DOCX, TXT, Markdown and HTML as choices.](app-still.webp)

## Next steps for your PDF

- Fix a typo: [edit PDF text on a Mac](https://yummyorange.com/blog/edit-pdf-on-mac)
- Email it: [compress a PDF to 1 MB](https://yummyorange.com/blog/compress-pdf-to-1mb-on-mac)
- Pull pages out as pictures: [convert a PDF to JPG, every page](https://yummyorange.com/blog/pdf-to-jpg-on-mac)

*Cover photo: [“Evolution of Readers”](https://commons.wikimedia.org/wiki/File:Evolution_of_Readers.jpg) by John Blyberg, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
