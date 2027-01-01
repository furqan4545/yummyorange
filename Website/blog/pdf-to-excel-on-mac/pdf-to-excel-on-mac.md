---
title: "How to Convert a PDF to Excel on a Mac (Free, Even Scans)"
description: "Convert a PDF to Excel on a Mac: copy table columns in Preview for free, or drag the whole PDF onto a free offline app that reads scans too."
date: "2026-12-07"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/pdf-to-excel-on-mac"
slug: "pdf-to-excel-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A laptop, a calculator, a mouse and an open notebook full of handwritten figures on a grey desk in soft window light."
tags: ["PDF to Excel", "XLSX", "Excel", "PDF", "Mac"]
lastUpdated: "2026-12-07"
---

To convert a PDF to Excel on a Mac without a converter, copy the table one column at a time. In Preview, choose **Tools > Text Selection**, hold **Option** and drag down a column, then paste it into Numbers or Excel. Apple says Option-drag "is useful for copying a column in a table" ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw1020/mac)). Preview can't save a PDF as Excel: its export formats stop at HEIC, JPEG, JPEG-2000, OpenEXR, PDF, PNG and TIFF ([Apple](https://support.apple.com/guide/preview/convert-image-file-types-prvw1012/mac)).

These steps are for macOS Golden Gate (27), checked in December 2026. Need a Word file instead? See [how to convert a PDF to Word on a Mac](https://yummyorange.com/blog/pdf-to-word-on-mac).

> **Key Takeaways**
>
> - **No Excel export in Preview.** Option-drag copies one column of a table at a time, for free.
> - **Excel for Microsoft 365** turns a screenshot of a table into cells with **Data > Data From Picture**. Its Get Data list for Mac has no PDF source.
> - **Whole PDF, offline:** a free drag-and-drop app writes an .xlsx with one sheet per page and reads scanned pages too.
> - **Online converters upload your PDF.** Smallpdf and iLovePDF only read scanned PDFs on paid plans.
> - **Check the sheet afterwards:** numbers stored as text, merged cells, page footers in cells, tables split over two sheets.

## Which way should you convert a PDF to Excel?

Pick by the PDF you have.

| Your PDF | Use | Uploads it? |
|---|---|---|
| One small table | Preview + Numbers or Excel | No |
| A scanned page, and you pay for Microsoft 365 | Excel's Data From Picture | Microsoft doesn't say |
| Many pages, or many PDFs | Free drag-and-drop app | No |
| A scan, no Microsoft 365 | Free drag-and-drop app | No |
| A one-off text PDF, nothing private | Online converter | Yes |

## Method 1: Copy columns from Preview (built in)

Preview copies the text of a PDF, and Option-drag limits it to one column ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw1020/mac)).

1. Open the PDF in Preview.
2. Choose **Tools > Text Selection**.
3. **Hold Option and drag down one column** of the table.
4. Choose **Edit > Copy**.
5. In Numbers or Excel, click the top cell of an empty column and paste.
6. Repeat for every column.
7. In Numbers, choose **File > Export To > Excel**, click **Save**, name the file and click **Export** ([Apple Numbers User Guide](https://support.apple.com/guide/numbers/export-to-excel-or-another-file-format-tan3b922d4ad/mac)).

**Check:** each column has as many rows as the PDF's table.

- **Why one column at a time?** PDF text has no cells. In our sample invoice, each row's text is one line with spaces between the values, no tabs. Pasted whole, a row tends to land in one cell.
- **Text won't select?** The page is probably a scan, a picture of text. Use Method 2 or 3, which read pictures.
- **Asked for a password?** Choose **Tools > Show Inspector**, click the Encryption Inspector button and enter it ([Apple](https://support.apple.com/guide/preview/prvw1499/mac)).
- **Nothing leaves your Mac.**

![Gustave Courbet's painting Le Désespéré, a wide-eyed young man clutching his hair with both hands, captioned 'Pasted the PDF table into Excel' above and 'Every row landed in one cell' below.](meme-column-a.jpg)

*Base image: [“Le Désespéré”](https://commons.wikimedia.org/wiki/File:Gustave_Courbet_-_Le_D%C3%A9sesp%C3%A9r%C3%A9_(1843).jpg) by Gustave Courbet, 1843 to 1845, public domain, via Wikimedia Commons; caption added.*

## Method 2: Excel's Data From Picture (Microsoft 365)

Excel for Mac can't open a PDF, and Microsoft's list of Get Data sources for Excel for Mac has no PDF entry. Only the Windows list has one ([Microsoft Support](https://support.microsoft.com/en-US/Excel/power-query-data-sources-in-excel-versions)). Excel can read a picture of a table, though, so it works for scans too ([Microsoft Support](https://support.microsoft.com/en-us/excel/insert-data-from-picture)).

1. Open the PDF in Preview and scroll to the table.
2. Press **Shift-Control-Command-4** and drag over the table. The screenshot goes to the clipboard.
3. In Excel, choose **Data > Data From Picture > Picture From Clipboard**.
4. Review the preview, fix what it got wrong, then click **Insert Data**.

**Check:** add up a column and compare it with the PDF's total.

- **Saved image instead?** Choose **Data > Data From Picture > Picture From File**.
- **Shoot it straight on.** Microsoft says to show only the data you want and to avoid pictures taken "from an angle".
- **One table per picture.** A 10-page report means 10 screenshots.
- **Needs Excel for Microsoft 365.** Microsoft's Mac steps don't say whether the picture is read on your Mac or online.
- **Languages:** Microsoft lists 21 supported, English, German and Spanish among them.

## Method 3: A free drag-and-drop app (offline, whole PDF)

Drag the PDF, press ⇧ Shift and let go on XLSX. That's how it works in YummyOrange, a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac, takes about 7 MB and runs entirely on your Mac. It uploads nothing and needs no account.

1. Select one or more PDFs in Finder.
2. Start dragging them, then press **⇧ Shift**. The Convert wheel opens under the pointer.
3. Let go on **XLSX**.

**Check:** invoice.pdf gets an invoice.xlsx beside it. The PDF doesn't change. If that name is taken, you get "invoice 2.xlsx".

![Three new Excel files, invoice.xlsx, price-list.xlsx and scan.xlsx, hang on a string under the Mac menu bar, each card showing a small preview of its spreadsheet.](app-still.webp)

*Three PDFs converted at once. By default the new .xlsx files hang under the notch for a moment; rest the pointer there to see them again.*

We ran it on a sample invoice, a two-page price list and a scanned copy of the invoice. Here's what came out:

- **One sheet per page,** named Page 1, Page 2 and so on. A table that runs over two pages stays on two sheets.
- **Everything on the page comes in.** The heading, the address and the footer ("Page 1 of 1") landed in cells too.
- **Numbers are numbers.** €1,620.00, a 5% discount and (€500.00) arrived as values with the same look, so SUM works. 2026-12-01 became a real date.
- **Leading zeros stay.** Customer number 004127 stayed text, zeros and all.
- **No merged cells** in any of our files.
- **Scans are read automatically** with Apple's built-in text recognition. Every price and total on our scan came through. Two one-digit quantities (1 and 6) were missed, and (€500.00) came in as text.
- **Password-protected PDFs are refused:** "is password-protected. Use Remove Password first." Drag it, press ⌘ Command, let go on **Remove Password**, type the password, then convert the "unlocked" copy. Only unlock files you're allowed to.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

<!-- UNIQUE INSIGHT: Cell-by-cell results of converting a real invoice, a two-page price list and a scanned invoice, read back from the XLSX files, including the two OCR misses and the footer that joined two columns. -->

## Method 4: Online converters

Adobe, Smallpdf and iLovePDF convert PDFs to Excel in a browser. All three upload your file first. Here's what their own pages said on December 7, 2026:

| Site | Free plan | Scanned PDFs | Your file is deleted |
|---|---|---|---|
| Adobe Acrobat online | Free in the browser; no limit shown on the tool's page | OCR mentioned only with the Acrobat Pro trial | "Unless you sign in to save it" |
| Smallpdf | "Free with some usage limits" | OCR needs Smallpdf Pro | After one hour |
| iLovePDF | 1 file and 15 MB per task | OCR needs Premium: US$7 a month, or US$48 a year | Within 2 hours |

*Sources: [Adobe](https://www.adobe.com/acrobat/online/pdf-to-excel.html), [Smallpdf](https://smallpdf.com/pdf-to-excel), iLovePDF's [tool](https://www.ilovepdf.com/pdf_to_excel), [pricing](https://www.ilovepdf.com/pricing) and [security](https://www.ilovepdf.com/help/security) pages.*

- **Bank statements, pay slips, medical bills:** keep them offline with Methods 1 to 3. Fake converter sites exist too. Read [is it safe to convert a PDF online?](https://yummyorange.com/blog/pdf-to-word-on-mac#is-it-safe-to-convert-a-pdf-online) first.
- **Prefer open source?** Tabula is a free download that exports CSV or Excel, but "only works on text-based PDFs, not scanned documents" ([Tabula](https://tabula.technology/)). Its last release, 1.2.1, came out in June 2018 ([GitHub](https://github.com/tabulapdf/tabula/releases)). We didn't test it here.

## Fix the spreadsheet after converting

Every converter guesses where the cells are. These are the Excel problems to check for, and the fixes.

- **SUM shows 0, or cells have green triangles:** the numbers are stored as text. Select the cells, click the error indicator and choose **Convert to Number** ([Microsoft Support](https://support.microsoft.com/en-us/office/convert-numbers-stored-as-text-to-numbers-40105f2a-fe79-4477-a171-c5bad0f0a885)).
- **1.234,50 stays text:** that's a decimal comma. Use `=NUMBERVALUE(A2, ",", ".")`, which turns "2.500,27" into 2500.27 ([Microsoft Support](https://support.microsoft.com/en-us/office/numbervalue-function-1b05c8cf-2bfa-4437-af70-596c7ea7d879)). The free app also leaves these as text, and dates like 12/01/2026 too.
- **Sort fails with "This operation requires the merged cells to be identically sized":** the range has merged cells. Microsoft's fix is to unmerge them ([Microsoft Learn](https://learn.microsoft.com/en-us/troubleshoot/office/excel/error-sort-a-range-merged-cell)). On a Mac, select the merged cell, then **Home > Merge & Center** ([Microsoft Support](https://support.microsoft.com/en-us/office/merge-and-unmerge-cells-5cbd15d5-9375-4540-907f-c673a93fcedf)).
- **Two columns in one cell, like "00431 Dahlia":** the columns sat close together, or a footer ran under both. On our price list, the page footer joined the Code and Plant columns; without it they split cleanly. For a 5-digit code, `=LEFT(A4,5)` gives the code and `=MID(A4,7,200)` the rest.
- **A table split over Page 1 and Page 2 sheets:** copy the rows from Page 2, skip its repeated header, and paste them under the last row of Page 1.
- **Titles, addresses and "Page 1 of 2" in cells:** delete those rows before you sort or total.
- **A scan with gaps:** OCR can miss a single digit. Compare each column's total with the PDF.
- **Only some pages hold the table:** [split the PDF](https://yummyorange.com/blog/split-pdf-on-mac) first and convert just those pages, so you get fewer sheets.

## FAQ

### Can I convert a PDF to Excel on a Mac for free?

Yes. Copy the table's columns from Preview into Numbers and export an Excel file, or use the free drag-and-drop app for the whole PDF. Online converters are free too, within their limits, but they upload the file.

### Can Preview save a PDF as an Excel file?

No. Preview exports HEIC, JPEG, JPEG-2000, OpenEXR, PDF, PNG and TIFF ([Apple](https://support.apple.com/guide/preview/convert-image-file-types-prvw1012/mac)). It can copy a column of a table with Option-drag.

### How do I convert a scanned PDF to Excel?

You need text recognition (OCR). Excel for Microsoft 365 reads a screenshot of the table with Data From Picture. The free app reads scanned pages on its own. Smallpdf and iLovePDF only do it on paid plans. To pull plain text out of a scan instead, see [how to copy text from a scanned PDF on a Mac](https://yummyorange.com/blog/copy-text-from-scanned-pdf-on-mac).

### Can Excel for Mac import a PDF?

Not directly. Microsoft's list of Get Data sources for Excel for Mac has no PDF entry, while the Windows list has one ([Microsoft Support](https://support.microsoft.com/en-US/Excel/power-query-data-sources-in-excel-versions)). Convert the PDF first, or screenshot the table and use Data From Picture.

### Why are my numbers stored as text after converting?

The converter couldn't read them as numbers, so it kept the text. Our test app did that with decimal commas like 1.234,50. Use **Convert to Number**, or `NUMBERVALUE` for decimal commas.

### Does converting change my PDF?

No. Preview only copies text, Excel reads a screenshot, and the free app writes a new .xlsx beside the PDF.

## More PDF jobs on a Mac

- Need a document, not a sheet? [Convert the PDF to Word](https://yummyorange.com/blog/pdf-to-word-on-mac).
- Sending the spreadsheet's source PDF? [Password protect the PDF](https://yummyorange.com/blog/password-protect-pdf-on-mac).
- Other formats? See [how to convert files on a Mac](https://yummyorange.com/blog/convert-files-on-mac).

*Steps follow Apple's Preview and Numbers guides for macOS Golden Gate (27) and Microsoft's Excel support pages, as of December 2026. App results come from our own test files, converted on December 7, 2026.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude), and every YummyOrange claim was checked against the app's own code before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
