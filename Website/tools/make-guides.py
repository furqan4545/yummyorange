#!/usr/bin/env python3
"""Writes the website's task pages ("guides"), the guides hub, sitemap.xml, robots.txt and llms.txt into public/.

Each guide answers one job people search for (edit a PDF, HEIC to JPG, save an Instagram video...) the way YummyOrange
does it, with steps, what else it can do and a short FAQ, plus JSON-LD (breadcrumbs, FAQ) that search engines and AI
assistants read. Every claim must be true of the app. Run after editing:

    python3 Website/tools/make-guides.py

A guide's "updated" is the day its words last changed in substance; it is its date on the page, in its JSON-LD and in
the sitemap. Leave it alone for a typo or a template change. "ways" compares the other ways to do the job on a Mac,
with Apple's own instructions linked, so the page answers the question even for someone who won't install anything.
"""
import datetime
import html
import json
import pathlib
import re

SITE = "https://yummyorange.com"
PUBLIC = pathlib.Path(__file__).resolve().parent.parent / "public"
BLOG = PUBLIC.parent / "blog"  # claude-blog articles: blog/<slug>/<slug>.md, built into public/<slug>.html by build-blog.py
TODAY = "2026-11-28"
ORG = {"@type": "Organization", "@id": f"{SITE}/#org", "name": "Epoxlab LLC", "url": "https://epoxlab.com"}

# Apple's own instructions, linked from the guides that compare the built-in ways.
APPLE_CONVERT_IMAGE = "https://support.apple.com/guide/mac-help/mchl97ff9142/mac"
APPLE_HEIF = "https://support.apple.com/en-us/116944"
APPLE_PREVIEW_PDF = "https://support.apple.com/guide/preview/prvw11580/mac"
APPLE_MOV_MP4 = "https://support.apple.com/en-us/120755"
REPO = "https://github.com/furqan4545/yummyorange"

APPLE_SCREEN_RECORDING_GUIDE = "https://support.apple.com/guide/mac-help/mh26782/mac"
X_VIDEO_HELP = "https://help.x.com/en/using-x/x-videos"
X_ARCHIVE_HELP = "https://help.x.com/en/managing-your-account/how-to-download-your-x-archive"
SCREEN_RECORDING_WAY = ("Screen recording", f"Built into macOS: press <strong>⇧⌘5</strong>, choose to record the screen or a part of it, then play the post. Works for anything you can watch, but in real time, and the sound option in <strong>Options</strong> is a microphone. It saves a .mov. See <a href=\"{APPLE_SCREEN_RECORDING_GUIDE}\">Apple’s guide to screen recording on a Mac</a>.")
WEBSITES_WAY = ("Downloader websites", "Paste the post’s link into a downloader site. Nothing to install, but they usually show ads, and you hand the link to a stranger’s site, which fetches the video for you.")
GMAIL_LIMITS = "https://support.google.com/mail/answer/6584"
OUTLOOK_LIMITS = "https://support.microsoft.com/en-us/office/sending-limits-in-outlook-com-279ee200-594c-40f0-9ec8-bb6af7735c2e"
YAHOO_LIMITS = "https://help.yahoo.com/kb/sln5673.html"
ICLOUD_MAIL_LIMITS = "https://support.apple.com/en-us/102198"
MAIL_DROP_LIMITS = "https://support.apple.com/en-us/108329"
APPLE_MAIL_DROP = "https://support.apple.com/guide/mail/mlhlp1050/mac"
APPLE_ICLOUD_SHARE = "https://support.apple.com/guide/mac-help/mchl91854a7a/mac"
APPLE_QT_EXPORT = "https://support.apple.com/guide/quicktime-player/qtp20e395859/mac"
APPLE_QT_TRIM = "https://support.apple.com/guide/quicktime-player/qtpf2115f6fd/mac"
APPLE_ENCODE_FINDER = "https://support.apple.com/guide/quicktime-player/qtp797f6599f/mac"
APPLE_SCREEN_RECORDING = "https://support.apple.com/en-us/102618"
DISCORD_FILES = "https://support.discord.com/hc/en-us/articles/25444343291031-File-Attachments-FAQ"
APPLE_PREVIEW_REDUCE = "https://support.apple.com/guide/preview/reduce-the-size-of-a-pdf-prvw1509/mac"
APPLE_COLORSYNC_FILTERS = "https://support.apple.com/guide/colorsync-utility/add-or-modify-quartz-filters-csync006/mac"
ADOBE_COMPRESS_PDF = "https://www.adobe.com/acrobat/online/compress-pdf.html"
APPLE_PREVIEW_CONVERT = "https://support.apple.com/guide/preview/convert-image-file-types-prvw1012/mac"
APPLE_AUTOMATOR = "https://support.apple.com/guide/automator/create-workflows-aut7cac58839/mac"
APPLE_PHOTOS_LOCATION = "https://support.apple.com/guide/personal-safety/manage-location-metadata-in-photos-ips0d7a5df82/web"
APPLE_PHOTOS_SETTINGS = "https://support.apple.com/guide/photos/photos-settings-pht5156cc968/mac"
APPLE_PREVIEW_LOCATION = "https://support.apple.com/guide/preview/prvw19865/mac"
EXIFTOOL = "https://exiftool.org/"
APPLE_TRANSFER = "https://support.apple.com/en-us/120267"
APPLE_MEDIA_WONT_PLAY = "https://support.apple.com/en-us/102644"
MS_HEVC = "https://apps.microsoft.com/detail/9NMZLZ57R3T7"
MS_CODECS = "https://support.microsoft.com/en-us/windows/codecs-in-media-player-d5c2cdcd-83a2-4805-abb0-c6888138e456"
VLC_CONVERT = "https://docs.videolan.me/vlc-user/desktop/3.0/en/basic/tipsandtricks/index.html"
HANDBRAKE_FEATURES = "https://handbrake.fr/features.php"
FFMPEG_STREAMCOPY = "https://ffmpeg.org/ffmpeg.html#Streamcopy"
TANGERINE_APP_STORE = "https://apps.apple.com/us/app/tangerine-file-converter/id6813034065?mt=12"
OPENSHELF = "https://github.com/Manan-Santoki/OpenShelf"
FILEE = "https://filee.sh/"
PERMUTE = "https://software.charliemonroe.net/permute/"
SETAPP_PRICING = "https://setapp.com/pricing"
SHUTTER_ENCODER = "https://www.shutterencoder.com/"
APPLE_SHORTCUTS_CONVERT = "https://support.apple.com/guide/shortcuts-mac/apd1d9413cfb/mac"
QT_SPLIT = "https://support.apple.com/guide/quicktime-player/split-a-movie-into-clips-qtpa2d90df3d/mac"
IMOVIE_SPLIT = "https://support.apple.com/guide/imovie/move-and-split-clips-mov16b2ea79a/mac"
IMOVIE_EXPORT = "https://support.apple.com/guide/imovie/export-a-movie-trailer-or-clip-as-a-file-move6e0cb2ad/mac"
PHOTOS_VIDEO = "https://support.apple.com/guide/photos/change-a-video-phte8a1fcd79/mac"
FFMPEG_SEGMENT = "https://ffmpeg.org/ffmpeg-formats.html#segment_002c-stream_005fsegment_002c-ssegment"
IMOVIE_VOLUME = "https://support.apple.com/guide/imovie/change-audio-volume-mov3b5ded23e/mac"
GARAGEBAND_MOVIE = "https://support.apple.com/guide/garageband/gbnd46f9a000/mac"
FCP = "https://www.apple.com/final-cut-pro/"
FCP_VOLUME = "https://support.apple.com/guide/final-cut-pro/adjust-volume-verc1fabb77/mac"
FCP_TEST_TONE = "https://support.apple.com/guide/final-cut-pro-logic-effects/test-oscillator-lgex93892b2c/mac"
FCP_TRACK = "https://support.apple.com/guide/final-cut-pro/track-an-effect-to-a-moving-object-ver02684fa6a/mac"
AUDACITY_GENERATORS = "https://www.audacityteam.org/manual/generators/"
IMOVIE_EFFECTS = "https://support.apple.com/guide/imovie/add-video-effects-movd17f56aaa/mac"
IMOVIE_PIP = "https://support.apple.com/guide/imovie/create-a-picture-in-picture-effect-mova1aaa682b/mac"
RESOLVE = "https://www.blackmagicdesign.com/products/davinciresolve"
APPLE_FINDER_CREATE_PDF = "https://support.apple.com/guide/mac-help/combine-files-into-a-pdf-mchl21ac2368/mac"
APPLE_SAVE_AS_PDF = "https://support.apple.com/guide/mac-help/save-a-document-as-a-pdf-on-mac-mchlp1531/mac"
APPLE_PREVIEW_PRINT = "https://support.apple.com/guide/preview/print-pdfs-and-images-prvw15175/mac"
ADOBE_JPG_TO_PDF = "https://www.adobe.com/acrobat/online/jpg-to-pdf.html"
APPLE_PREVIEW_PASSWORD = "https://support.apple.com/guide/preview/password-protect-a-pdf-prvw587dd90f/mac"
ADOBE_PROTECT_PDF = "https://www.adobe.com/acrobat/online/password-protect-pdf.html"
APPLE_PREVIEW_RESIZE = "https://support.apple.com/guide/preview/crop-resize-or-rotate-an-image-prvw2015/mac"
APPLE_PHOTOS_EXPORT = "https://support.apple.com/guide/photos/export-photos-videos-slideshows-and-memories-pht6e157c5f/mac"
KEYNOTE_EXPORT = "https://support.apple.com/guide/keynote/export-to-powerpoint-or-another-file-format-tana0d19882a/mac"
KEYNOTE_APP_STORE = "https://apps.apple.com/us/app/keynote-design-presentations/id361285480?platform=mac"
FREEFORM_EXPORT = "https://support.apple.com/guide/freeform/export-a-board-as-a-pdf-frfm201900c07/mac"
ADOBE_EXPRESS_COLLAGE = "https://www.adobe.com/express/create/photo-collage"
PHOTOS_LIVE_GIF = "https://support.apple.com/guide/photos/phtfd7a526c7/mac"
SHORTCUTS_INTRO = "https://support.apple.com/guide/shortcuts-mac/apdf22b0444c/mac"
GIFSKI = "https://apps.apple.com/us/app/gifski/id1351639930?mt=12"
WEBP_GOOGLE = "https://developers.google.com/speed/webp"
QT_PLAY = "https://support.apple.com/guide/quicktime-player/qtp6cee0761b/mac"
IMOVIE_SPEED = "https://support.apple.com/guide/imovie/mov6c442b2eb/mac"
FFMPEG_ATEMPO = "https://ffmpeg.org/ffmpeg-filters.html#atempo"
IMOVIE_CROP = "https://support.apple.com/guide/imovie/mova56757e7e/mac"
QT_GUIDE = "https://support.apple.com/guide/quicktime-player/toc"
FFMPEG_CROP = "https://ffmpeg.org/ffmpeg-filters.html#crop"
QR_IPHONE = "https://support.apple.com/en-us/102680"
PREVIEW_LIVE_TEXT = "https://support.apple.com/guide/preview/prvw625a5b2c/mac"
DRIVE_OCR = "https://support.google.com/drive/answer/176692"
CALIBRE_CONVERT = "https://manual.calibre-ebook.com/conversion.html"
PAGES_EXPORT = "https://support.apple.com/guide/pages/tance1161f26/mac"
IWORK_CONVERT = "https://support.apple.com/en-us/105050"
LIBREOFFICE = "https://www.libreoffice.org/"
MUSIC_MP3 = "https://support.apple.com/en-us/120493"
QT_REMOVE_AUDIO = "https://support.apple.com/guide/quicktime-player/qtp5a44f7279/mac"
FACTS = "Free and open source (MIT) · macOS 13 Ventura or later · Apple silicon · about 7 MB"
APP_ID = f"{SITE}/#app"

LINK_NOTES = [
    "First use: asks, then fetches <a href=\"https://github.com/yt-dlp/yt-dlp\">yt-dlp</a>, about 37 MB, checksum-checked.",
    "Sign-in-only posts: it asks, every time, before using your sign-in.",
    "No YummyOrange server: the video comes straight to your Mac.",
    "Save only your own posts, or ones the owner allows.",
]

GUIDES = [
    {
        "slug": "edit-pdf-on-mac", "group": "PDF",
        "title": "Edit PDF text on Mac for free, in the same font – YummyOrange",
        "desc": "Change the words already in a PDF on your Mac, in the PDF’s own font, even on scanned pages with recognized text. Preview can’t. Free, nothing uploaded.",
        "h1": "Edit PDF text on a Mac",
        "short": "Change a line of a PDF’s text in its own font, or add text.",
        "updated": "2026-12-05",
        "lede": "To change the words in a PDF on a Mac, open it in YummyOrange’s <strong>Edit PDF</strong>, click a line and type. The new words keep the PDF’s own font.",
        "figure_alt": "The Edit PDF window with a quote open, its title line selected for editing in the PDF’s own font.",
        "how": "edit a PDF",
        "steps": [
            "Drag the PDF and press <strong>⌘ Command</strong>.",
            "Let go on <strong>Edit PDF…</strong>.",
            "Click a line and change its words, or add text.",
            "Save. “name edited.pdf” appears beside the original.",
        ],
        "meme": [("Me", "Fixing one typo in this PDF."), ("Preview", "I can add a text box on top."), ("YummyOrange", "Click the line, type. Same font.")],
        "ways_title": "Ways to edit a PDF on a Mac",
        "ways": [
            ("Preview", f"Built in. Adds text boxes, notes and signatures on top; can’t change the text there. <a href=\"{APPLE_PREVIEW_PDF}\">Apple’s guide</a>."),
            ("YummyOrange Edit PDF", "Changes text line by line; also adds and moves text, highlights, signs. Checks nothing else moved."),
            ("Word or Pages", "For a big rewrite: convert to <strong>DOCX</strong> with <strong>⇧ Shift</strong>, edit, export a PDF. Layout can shift."),
        ],
        "more_title": "More you can do with a PDF",
        "more": [
            "<strong>Organize…</strong> pages: reorder, rotate, duplicate, delete, insert.",
            "<strong>Merge</strong> PDFs, or <strong>Split Pages</strong> into one per page.",
            "<a href=\"compress-pdf-to-1mb-on-mac\">Get a PDF under 1 MB</a> with <strong>Compress to…</strong>.",
            "<a href=\"password-protect-pdf-on-mac\"><strong>Add Password</strong></a>, <strong>PDF/A</strong>, <strong>Strip Metadata</strong>, <strong>Extract Text</strong>.",
        ],
        "faq": [
            ("What if the PDF’s font lacks a letter?", "A PDF often carries only the letters it uses. A missing one, like “€”, is brought in from a font on your Mac."),
            ("Can I edit a scanned PDF?", "Yes, if the scan has recognised text (OCR); new words use the closest matching font. Without OCR, you can only add text."),
            ("Can I edit a password-protected PDF?", "Remove it first: drag the PDF, press <strong>⌘ Command</strong>, let go on <strong>Remove Password</strong> and type it. Edit the unlocked copy."),
            ("Is my PDF uploaded?", "No. Editing happens on your Mac."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["password-protect-pdf-on-mac", "pdf-to-word-on-mac", "compress-pdf-to-1mb-on-mac"],
    },
    {
        # A claude-blog article only (blog/merge-pdf-on-mac), added from the keyword map (6 Dec 2026): this entry puts it on
        # the hub, the sitemap and llms.txt. Its still is the app's own Organize… window with three PDFs merged.
        "slug": "merge-pdf-on-mac", "group": "PDF",
        "title": "Merge PDF on Mac: combine PDF files into one",
        "desc": "Merge PDF files on a Mac with Preview, Finder or one drag in a free app. Combine PDFs and pictures, keep bookmarks, nothing uploaded.",
        "h1": "Merge PDF files on a Mac",
        "tile": "Merge PDF",
        "updated": "2026-12-06",
        "related": ["jpg-to-pdf-on-mac", "compress-pdf-to-1mb-on-mac", "edit-pdf-on-mac"],
    },
    {
        # A claude-blog article only (blog/split-pdf-on-mac), added from the keyword map (7 Dec 2026). Its tile still was drawn by the release app's --snapshot.
        "slug": "split-pdf-on-mac", "group": "PDF",
        "title": "Split PDF on Mac: extract, delete or separate pages",
        "desc": "Split a PDF on a Mac with Preview or one drag in a free app: pull out pages, delete pages or save every page as its own PDF. Nothing uploaded.",
        "h1": "Split a PDF on a Mac",
        "tile": "Split PDF",
        "updated": "2026-12-07",
        "related": ["merge-pdf-on-mac", "compress-pdf-to-1mb-on-mac", "pdf-to-jpg-on-mac"],
    },
    {
        "slug": "pdf-to-word-on-mac", "group": "PDF",
        "title": "Convert PDF to Word (DOCX) on Mac for free – YummyOrange",
        "desc": "Turn a PDF into an editable Word document on your Mac: drag it, press Shift, let go on DOCX. Also TXT, Markdown, EPUB, PPTX, XLSX and images. Free, nothing uploaded.",
        "h1": "Convert a PDF to Word on a Mac",
        "short": "PDF to an editable DOCX, and to TXT, Markdown, EPUB, PPTX, XLSX or images.",
        "lede": "To convert a PDF to Word on a Mac, drag it, press <strong>⇧ Shift</strong> and let go on <strong>DOCX</strong>. YummyOrange saves an editable Word file next to it.",
        "how": "convert a PDF to Word",
        "steps": [
            "Drag the PDF and press <strong>⇧ Shift</strong>.",
            "Let go on <strong>DOCX</strong>.",
            "“name.docx” appears beside the PDF. Open it in Word or Pages.",
        ],
        "ways": [
            ("DOCX (Word)", "To edit the text in Word or Pages."),
            ("TXT or Markdown", "Just the text, reflowed. Scanned pages are read with text recognition (OCR)."),
            ("PNG, JPG or SVG", "A picture of each page: <a href=\"pdf-to-jpg-on-mac\">every page as a JPG</a>."),
            ("EPUB, PPTX or XLSX", "An ebook, slides or a spreadsheet, from the same wheel."),
        ],
        "ways_title": "Which format to choose",
        "meme": [("Me", "I need to edit this PDF in Word."), ("The PDF", "I’m a PDF. Not a DOCX."), ("YummyOrange", "⇧ Shift, DOCX. Saved right beside you.")],
        "more_title": "Everything a PDF can become",
        "more": [],
        "faq": [
            ("Is the Word file editable?", "Yes. The text comes across as editable text. A very complex layout may need tidying in Word or Pages."),
            ("Can I convert several PDFs at once?", "Yes. Select them all and drag them together."),
            ("Can I turn a Word file back into a PDF?", "Yes. Word (DOCX, DOC), RTF, HTML, TXT, Markdown, ODT and Pages documents convert to PDF too."),
            ("Does it upload my PDF?", "No. The conversion runs on your Mac; nothing is sent anywhere."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["edit-pdf-on-mac", "copy-text-from-scanned-pdf-on-mac", "convert-files-on-mac"],
    },
    {
        # A claude-blog article only (blog/pdf-to-excel-on-mac), added from the keyword map (7 Dec 2026). Its tile still was drawn by the release app's --snapshot.
        "slug": "pdf-to-excel-on-mac", "group": "PDF",
        "title": "PDF to Excel on Mac: convert tables free, even scans",
        "desc": "Convert a PDF to Excel on a Mac: copy columns in Preview, picture a table into Excel, or one drag in a free app. One sheet per page, scans read, nothing uploaded.",
        "h1": "Convert a PDF to Excel on a Mac",
        "tile": "PDF to Excel",
        "updated": "2026-12-07",
        "related": ["pdf-to-word-on-mac", "copy-text-from-scanned-pdf-on-mac", "password-protect-pdf-on-mac"],
    },
    {
        "slug": "compress-pdf-to-1mb-on-mac", "group": "PDF",
        "title": "Compress PDF to 1 MB on Mac: 4 free ways – YummyOrange",
        "desc": "Shrink a PDF to 1 MB, 2 MB or any size on a Mac for an email or upload limit, in one drag or with Preview. What each way does to the pictures and text.",
        "h1": "Compress a PDF to 1 MB on a Mac",
        "short": "A PDF made to fit 1 MB, 2 MB or any limit you type.",
        "tile": "PDF to 1 MB",
        "updated": "2026-12-05",
        "figure_alt": "The Tools wheel open under a dragged PDF, the pointer on Compress To, with Compress, Split Pages, Edit PDF and the other PDF tools around it.",
        "lede": "To compress a PDF to 1 MB on a Mac, use YummyOrange’s <strong>Compress to…</strong> and type 1. It keeps the sharpest copy that fits, with nothing uploaded.",
        "how": "compress a PDF to 1 MB",
        "steps": [
            "Drag the PDF and press <strong>⌘ Command</strong>.",
            "Let go on <strong>Compress to…</strong>.",
            "In <strong>At most</strong>, type 1 (MB) and click <strong>Compress</strong>.",
            "“name compressed.pdf” appears beside the original, at 1 MB or less.",
        ],
        "meme": [("Me", "I need this PDF under 1 MB."), ("Preview", "Smaller, sure. How small? Check yourself."), ("YummyOrange", "Type 1. Sharpest copy that fits.")],
        "ways_title": "Four ways to shrink a PDF on a Mac",
        "ways": [
            ("Preview", f"Built in. <strong>File › Export</strong>, <strong>Reduce File Size</strong> filter. No size to aim at. <a href=\"{APPLE_PREVIEW_REDUCE}\">Apple’s Preview guide</a>."),
            ("ColorSync Utility", f"Built in. Make your own Quartz filter; <strong>Apply</strong> changes the file, so use a copy. <a href=\"{APPLE_COLORSYNC_FILTERS}\">Apple’s filter guide</a>."),
            ("YummyOrange Compress to…", "Type a size in MB. Pictures re-saved as JPEG, 200 down to 36 DPI, until it fits."),
            ("Adobe Acrobat online", f"Upload, then pick High, Medium or Low. In December 2026, <a href=\"{ADOBE_COMPRESS_PDF}\">free with limited use</a>, up to 2 GB."),
        ],
        "more_title": "More you can do with a PDF",
        "more": [
            "<strong>Compress</strong>: one smaller copy, no size to aim at.",
            "Locked PDF? <strong>Remove Password</strong> first.",
            "<strong>Compress to…</strong> also shrinks photos, videos and sound files.",
        ],
        "faq": [
            ("How do I make a PDF smaller than 2 MB?", "Type 2 in <strong>At most</strong>. Any size from 0.001 MB works."),
            ("What if it can’t get the PDF under 1 MB?", "It says the smallest size it made and saves nothing. Only pictures shrink, so delete pages with <strong>Organize…</strong> or use <strong>Split Pages</strong>."),
            ("Will the text stay sharp and selectable?", "Yes. Only pictures and scanned pages are saved again; text and drawings are copied as they are."),
            ("Is 1 MB 1,000 KB or 1,024 KB?", "YummyOrange counts 1 MB as 1,000,000 bytes, so the copy also fits sites that use 1,048,576."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["compress-files-on-mac", "edit-pdf-on-mac", "pdf-to-jpg-on-mac"],
    },
    {
        "slug": "pdf-to-jpg-on-mac", "group": "PDF",
        "title": "Convert all PDF pages to JPG on Mac: 3 ways – YummyOrange",
        "desc": "Turn every page of a PDF into its own JPG or PNG on a Mac: drag, press Shift, let go on JPG. Also Preview and Automator, and the resolution you get.",
        "h1": "Convert a PDF to JPG on a Mac, every page",
        "short": "Every page of a PDF as its own JPG or PNG, numbered.",
        "tile": "PDF to JPG",
        "updated": "2026-12-05",
        "figure_alt": "The Convert wheel open under a dragged PDF, the pointer on JPG, with PNG, SVG, DOCX, TXT, Markdown, EPUB, PPTX and XLSX around it.",
        "lede": "To convert every page of a PDF to JPG on a Mac, drop it on <strong>JPG</strong> in YummyOrange’s Convert wheel. Each page becomes its own numbered picture.",
        "how": "convert a PDF to JPG",
        "steps": [
            "Drag the PDF and press <strong>⇧ Shift</strong>.",
            "Let go on <strong>JPG</strong> (or <strong>PNG</strong>).",
            "Pages appear beside it: “name page 1.jpg”, “name page 2.jpg”…",
        ],
        "meme": [("Me", "Every page of this PDF as JPG?"), ("Preview", "Sure. One export per page."), ("Me", "It’s a long PDF."), ("YummyOrange", "⇧ Shift, JPG. Every page, numbered.")],
        "ways_title": "Three ways, and when to use each",
        "ways": [
            ("Preview", f"Built in. <strong>File › Export</strong> saves one page at a time. Fine for one page. <a href=\"{APPLE_PREVIEW_CONVERT}\">Apple’s guide</a>."),
            ("Automator", f"Built in. An <a href=\"{APPLE_AUTOMATOR}\">Automator</a> workflow with <strong>Render PDF Pages as Images</strong>: every page, your resolution, random names."),
            ("YummyOrange", "Every page at 200 DPI, numbered, for one PDF or several. Filled-in forms, stamps and highlights drawn in."),
        ],
        "more_title": "More you can do with a PDF’s pages",
        "more": [
            "<strong>SVG</strong>, same wheel: each page as a drawing.",
            "<strong>Split Pages</strong> (<strong>⌘ Command</strong>): one PDF per page.",
            "<strong>Resize…</strong> or <strong>Compress to…</strong> the pictures afterwards.",
            "<a href=\"jpg-to-pdf-on-mac\"><strong>Make PDF</strong></a> turns pictures back into one PDF.",
        ],
        "faq": [
            ("What resolution are the pictures?", "200 DPI, fixed: US Letter is 1700 × 2200 pixels, A4 about 1653 × 2338. Very large pages stop at 6000 pixels on the long side."),
            ("JPG or PNG?", "JPG: smaller files, saved at 90% quality. PNG: no loss, so small text stays crisp, but bigger files."),
            ("Where do the pictures go?", "Next to the PDF, no folder. A one-page PDF gives “name.jpg”. For a long PDF, put it in its own folder first."),
            ("What about a password-protected PDF?", "Remove it first: drag the PDF, press <strong>⌘ Command</strong>, let go on <strong>Remove Password</strong>. Convert the unlocked copy."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["jpg-to-pdf-on-mac", "pdf-to-word-on-mac", "compress-pdf-to-1mb-on-mac"],
    },
    {
        "slug": "convert-files-on-mac", "group": "Converting",
        "title": "Free file converter for Mac: image, video, PDF – YummyOrange",
        "desc": "Convert images, video, audio, PDFs, documents, ebooks and subtitles on your Mac: drag a file, press Shift, let go on a format. Free, open source, offline.",
        "h1": "Convert any file on your Mac",
        "short": "Every format YummyOrange converts between, in one place.",
        "lede": "YummyOrange converts images, video, audio, PDFs, documents, ebooks, slides, spreadsheets and subtitles on your Mac, for free. Nothing is uploaded; the original is never changed.",
        "how": "convert a file",
        "steps": [
            "Drag a file and press <strong>⇧ Shift</strong>.",
            "Let go on the format you want.",
            "“name.ext” appears beside the original, or “name 2.ext” if taken.",
        ],
        "ways": [
            ("Several files", "Select them and drag them together. Each new file lands beside its original."),
            ("A mix of kinds", "The wheel offers only the formats every file can reach."),
            ("A link", "From YouTube, X, Instagram, TikTok or Threads, saved as MP4, MP3, M4A or WAV."),
        ],
        "ways_title": "Several files, a mix, or a link",
        "meme": [("Me", "DOCX to PDF, on a plane."), ("Wi-Fi", "Connecting…"), ("YummyOrange", "⇧ Shift, PDF. No internet needed.")],
        "table": [
            ("Images", "JPG, PNG, HEIC, WebP, TIFF, AVIF, GIF, BMP, PDF, PPTX"),
            ("Video", "MP4, MOV, MKV, WebM, AVI, WMV, GIF, MP3, M4A, WMA"),
            ("Audio", "MP3, M4A, WAV, FLAC, OGG, Opus, AIFF, WMA"),
            ("PDF", "PNG, JPG, SVG, DOCX, TXT, Markdown, EPUB, PPTX, XLSX"),
            ("Documents (DOCX, DOC, RTF, HTML, TXT, Markdown, ODT)", "PDF, each other, EPUB"),
            ("EPUB and Pages", "PDF, DOCX, TXT, Markdown, HTML, RTF, EPUB"),
            ("PowerPoint (PPTX, PPT)", "PDF, PNG, JPG, PPTX"),
            ("Spreadsheets (XLSX, XLS, ODS, CSV, TSV)", "Each other, PDF"),
            ("Subtitles", "SRT ↔ VTT, TXT"),
            ("Folders and mixed selections", "ZIP, TAR, GZIP"),
            ("Links from YouTube, X, Instagram, TikTok, Threads", "MP4, MP3, M4A, WAV"),
        ],
        "faq": [
            ("Do I need to install anything else?", "No. Audio and video use ffmpeg; if your Mac lacks it, YummyOrange downloads its own copy once, about 12 MB. WebP works the same way."),
            ("Does it work offline?", "Yes. Everything except downloads from links runs on your Mac with no internet."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["heic-to-jpg-on-mac", "pages-to-word-on-mac", "epub-to-pdf-on-mac", "best-free-file-converter-for-mac"],
    },
    {
        "slug": "heic-to-jpg-on-mac", "group": "Converting",
        "title": "Convert HEIC to JPG on Mac: 4 free ways – YummyOrange",
        "desc": "Turn iPhone HEIC photos into JPG on a Mac for free: in one drag with YummyOrange, or with Finder, Preview or Photos. The steps for each, and which to use.",
        "h1": "Convert HEIC photos to JPG on a Mac",
        "short": "iPhone photos to JPG, PNG, WebP or PDF, many at once.",
        "updated": "2026-12-05",
        "lede": "To convert HEIC to JPG on a Mac, drop the photos on <strong>JPG</strong> in YummyOrange’s Convert wheel, or use Finder, Preview or Photos. All free, nothing uploaded.",
        "figure_alt": "The Convert wheel open under a dragged photo, the pointer on JPG, with PNG, WebP, TIFF, AVIF, GIF, BMP, PDF and PPTX around it.",
        "how": "convert HEIC to JPG",
        "steps": [
            "Select the HEIC photos and start dragging them.",
            "Press <strong>⇧ Shift</strong>, then let go on <strong>JPG</strong>.",
            "A JPG copy of each appears beside it. The HEIC stays.",
        ],
        "meme": [("Me", "Sending my iPhone photos to a friend."), ("Friend’s Windows PC", "Can’t open .heic."), ("YummyOrange", "⇧ Shift, JPG. Try this one.")],
        "ways_title": "Four free ways, and when to use each",
        "ways": [
            ("Finder", f"Built in since Monterey. Control-click › <strong>Quick Actions</strong> › <strong>Convert Image</strong>, pick JPEG and a size. <a href=\"{APPLE_CONVERT_IMAGE}\">Apple’s guide</a>."),
            ("Preview", "Built in. <strong>File › Export</strong>, Format JPEG, pick the quality. Good for one photo."),
            ("Photos", "Built in. <strong>File › Export › Export Photos</strong>, Photo Kind JPEG. For photos only in your library."),
            ("YummyOrange", "One drag for one photo or many. Also PNG, WebP, AVIF, TIFF, GIF, BMP or PDF."),
        ],
        "more_title": "More you can do with photos",
        "more": [
            "With <strong>⌘ Command</strong>: <strong>Compress to…</strong>, <strong>Resize…</strong>, <strong>Crop…</strong>.",
            "<strong>Make PDF</strong> or <a href=\"make-photo-collage-on-mac\"><strong>Collage…</strong></a> from several photos.",
            "<strong>Add Background…</strong>: wallpaper, gradient or colour behind a photo.",
            "<strong>PPTX</strong>, on the Convert wheel: one slide per photo.",
        ],
        "faq": [
            ("What is HEIC?", "The format iPhones save photos in, to save space. Many Windows PCs, websites and apps can’t open it, so JPG is safer for sharing."),
            ("Does converting HEIC to JPG lose quality?", "A little: JPG is lossy, saved at 85% quality. PNG or TIFF lose nothing, in much bigger files."),
            ("Are the date, camera details and location kept?", "Yes, including GPS location. To share without them: drag, press <strong>⌘ Command</strong>, let go on <strong>Strip Metadata</strong>. <a href=\"remove-metadata-on-mac\">More on removing location</a>."),
            ("How do I stop my iPhone taking HEIC photos?", f"On the iPhone: Settings › Camera › Formats › <strong>Most Compatible</strong>. New photos are JPEG and take more space. <a href=\"{APPLE_HEIF}\">Apple’s HEIF guide</a>."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["webp-to-jpg-on-mac", "resize-images-on-mac", "remove-metadata-on-mac"],
    },
    {
        "slug": "remove-metadata-on-mac", "group": "Converting",
        "title": "Remove location from photos and videos on Mac – YummyOrange",
        "desc": "Remove the location, date and camera details from photos, videos and PDFs on a Mac before you share them: in one drag, or with Photos, Preview or exiftool.",
        "h1": "Remove location and metadata on a Mac",
        "short": "Copies of photos, videos and PDFs with no location or camera details.",
        "tile": "Remove metadata",
        "updated": "2026-12-05",
        "figure_alt": "The Tools wheel open under a dragged photo, the pointer on Strip Metadata, with Compress, Resize, Crop, Redact and the other image tools around it.",
        "lede": "To remove location and other metadata from a photo or video on a Mac, use YummyOrange’s <strong>Strip Metadata</strong>. It saves a clean copy beside the original.",
        "how": "remove metadata from a photo or video",
        "steps": [
            "Select the photos, videos or PDFs and start dragging.",
            "Press <strong>⌘ Command</strong> and let go on <strong>Strip Metadata</strong>.",
            "A clean copy, like “IMG_0412 clean.heic”, appears beside each.",
            "The original keeps its details.",
        ],
        "meme": [("Me", "Converted it to JPG. Location gone?"), ("The JPG", "Still has your location, actually."), ("YummyOrange", "Strip Metadata. Clean copy, no location.")],
        "ways_title": "Ways to remove location and metadata on a Mac",
        "ways": [
            ("Photos", f"Built in. For library photos: <strong>Image › Location › Hide Location</strong>. <a href=\"{APPLE_PHOTOS_LOCATION}\">Apple’s guide</a>."),
            ("Preview", f"Built in. <strong>Tools › Show Location Info</strong>, then <strong>Remove Location Info</strong>. One photo; changes that file. <a href=\"{APPLE_PREVIEW_LOCATION}\">Apple’s guide</a>."),
            ("YummyOrange Strip Metadata", "Photos, videos, sound files or PDFs, many at once, one kind per drag. RAW and WebP become PNG."),
            ("exiftool", f"For Terminal: <code>exiftool -all= photo.jpg</code>, no re-encoding. On MOV and MP4 it removes most, not all, says <a href=\"{EXIFTOOL}\">ExifTool</a>."),
            ("iPhone share sheet", "From an iPhone or iPad: Share, <strong>Options</strong>, turn off <strong>Location</strong>. “Location Not Included” then shows."),
        ],
        "more_title": "More to check before you share",
        "more": [
            "<strong>Redact…</strong> hides faces, names or numbers, in photos or videos.",
            "<strong>Crop…</strong> cuts away the edges of a photo or video.",
            "<strong>Add Password</strong> locks a PDF before you send it.",
        ],
        "faq": [
            ("Does it remove the location from photos?", "Yes, and the date taken, camera and lens: all EXIF, TIFF, IPTC and XMP. JPEG and HEIC are re-saved at 95%; PNG loses nothing."),
            ("Can I remove metadata from a video without losing quality?", "Yes. Copied without re-encoding, minus location, date and data tracks like GoPro’s GPS. Subtitles stay, and some DJI drones put GPS there."),
            ("What does it remove from a PDF?", "Title, author, subject, keywords, the app it came from, and names and dates on comments. Pages, links and bookmarks stay."),
            ("Does converting or compressing remove the location?", "No. Converting to JPG, PNG or HEIC, <strong>Compress</strong>, <strong>Half Size</strong> and <strong>Rotate</strong> keep it. Only <strong>Strip Metadata</strong> removes it."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["heic-to-jpg-on-mac", "blur-part-of-video-on-mac", "convert-files-on-mac"],
    },
    {
        "slug": "mov-to-mp4-on-mac", "group": "Video and audio",
        "title": "Convert MOV to MP4 on Mac for free: 3 ways – YummyOrange",
        "desc": "Turn MOV screen recordings and iPhone videos into MP4 on a Mac: drag, press Shift, let go on MP4. When renaming the file works, when it doesn’t, and iMovie.",
        "h1": "Convert MOV to MP4 on a Mac",
        "short": "Screen recordings and iPhone videos to MP4, GIF or MP3.",
        "updated": "2026-12-05",
        "lede": "To convert MOV to MP4, drag it, press <strong>⇧ Shift</strong> and let go on <strong>MP4</strong> in YummyOrange. You get an H.264 MP4 that almost every phone, PC and website plays.",
        "figure_alt": "The Convert wheel open under a dragged video, the pointer on MP4, with MKV, WebM, AVI, WMV, GIF, MP3, M4A and WMA around it.",
        "how": "convert MOV to MP4",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Drag the video and press <strong>⇧ Shift</strong>.",
            "Let go on <strong>MP4</strong>. “name.mp4” is saved beside the original.",
        ],
        "meme": [("Me", "Can I just rename .mov to .mp4?"), ("Apple’s guide", "Only if it’s H.264."), ("My iPhone video", "I’m HEVC."), ("YummyOrange", "⇧ Shift, MP4. Now it’s H.264.")],
        "ways_title": "Three ways on a Mac",
        "ways": [
            ("Rename to .mp4", f"If <strong>File › Get Info</strong> lists H.264, change the extension. Instant; not for HEVC. <a href=\"{APPLE_MOV_MP4}\">Apple’s guide</a>."),
            ("iMovie", "Add the clip to a movie, then <strong>Share › Export File</strong>. Can lower resolution and quality; more steps."),
            ("YummyOrange", "Drag, <strong>⇧ Shift</strong>, <strong>MP4</strong>. H.264 MOVs are copied over, no loss; HEVC becomes H.264. Several at once."),
        ],
        "more_title": "More with a video",
        "more": [
            "Convert to <strong>MKV</strong>, <strong>WebM</strong>, <strong>AVI</strong>, <strong>WMV</strong> or <a href=\"video-to-gif-on-mac\"><strong>GIF</strong></a>.",
            "Just the sound: <strong>MP3</strong>, <strong>M4A</strong> or <strong>WMA</strong>.",
            "<strong>⌘ Command</strong>: <strong>Compress</strong>, <strong>Trim…</strong>, <strong>Split…</strong>, <strong>Crop…</strong>, <strong>Speed…</strong>, <strong>Mute</strong>.",
            "<strong>Merge</strong> two or more videos into one.",
        ],
        "faq": [
            ("Can I just rename .mov to .mp4?", f"Only if it’s H.264: check <strong>File › Get Info</strong> first (<a href=\"{APPLE_MOV_MP4}\">Apple’s guide</a>). iPhone videos are often HEVC and need converting."),
            ("Why won’t my MOV play on Windows, or upload to a website?", "Usually it’s HEVC, which many Windows PCs and websites can’t play. An H.264 MP4 fixes it. More: <a href=\"iphone-video-wont-play-on-windows\">iPhone videos on Windows</a>."),
            ("Does converting lose quality?", "Not for H.264 MOVs with AAC sound: they’re copied into the MP4 untouched. HEVC ones, like most iPhone videos, are re-encoded and lose a little."),
            ("Do I need ffmpeg?", "You don’t install it. If your Mac lacks ffmpeg, YummyOrange downloads its own copy once, about 12 MB, from yummyorange.com."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["video-to-gif-on-mac", "iphone-video-wont-play-on-windows", "convert-video-to-mp4-on-mac"],
    },
    {
        "slug": "iphone-video-wont-play-on-windows", "group": "Video and audio",
        "title": "iPhone video won’t play on Windows: the fix – YummyOrange",
        "desc": "Why iPhone videos won’t play on Windows (they’re HEVC) and the fixes: make an H.264 MP4 on a Mac, change an iPhone setting, or add Microsoft’s extension.",
        "h1": "Fix iPhone videos that won’t play on Windows",
        "short": "Why it happens, and how to make an MP4 a Windows PC plays.",
        "tile": "iPhone video on Windows",
        "updated": "2026-12-05",
        "figure_alt": "The Convert wheel open under a dragged iPhone video, the pointer on MP4, with MKV, WebM, AVI, WMV, GIF, MP3, M4A and WMA around it.",
        "lede": "iPhone videos won’t play on Windows when they’re HEVC, which needs a paid extension. Make an H.264 MP4: drag, press <strong>⇧ Shift</strong>, let go on <strong>MP4</strong>.",
        "how": "convert an iPhone video for Windows",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Video only in Photos? Drag it to the desktop first.",
            "Drag the .mov, press <strong>⇧ Shift</strong>, let go on <strong>MP4</strong>.",
            "Copy “name.mp4” to the PC. No extension needed.",
        ],
        "meme": [("Me", "Sent my iPhone video to a PC."), ("Windows", "HEVC? Extension sold separately."), ("YummyOrange", "⇧ Shift, MP4. Plays out of the box.")],
        "ways_title": "Other ways to fix it",
        "ways": [
            ("Change the iPhone setting", f"<strong>Settings › Camera › Formats › Most Compatible</strong>. Only new videos; they take more space. <a href=\"{APPLE_HEIF}\">Apple’s guide</a>."),
            ("QuickTime Player", f"<strong>File › Export As</strong>; for 4K or 1080p, <strong>Greater Compatibility</strong>. Rename the .mov to .mp4. <a href=\"{APPLE_QT_EXPORT}\">Apple’s guide</a>."),
            ("Finder", f"Built in. Control-click › <strong>Services › Encode Selected Video Files</strong>, pick an H.264 setting. <a href=\"{APPLE_ENCODE_FINDER}\">Apple’s tips</a>."),
            ("Import over USB", f"Apple Devices on the PC, import with Microsoft Photos. HEVC <a href=\"{APPLE_TRANSFER}\">“might be converted”</a> unless Keep Originals is set."),
        ],
        "more_title": "More for iPhone videos",
        "more": [
            "<strong>Compress</strong>: a smaller MP4, at most 1080p.",
            "<strong>Compress to…</strong>: fits a size in MB, for email.",
            "<strong>Trim…</strong>, <strong>Split…</strong>, <strong>Crop…</strong>, <strong>Speed…</strong>, <strong>Mute</strong> with <strong>⌘ Command</strong>.",
            "Just the sound as <strong>MP3</strong> or <strong>M4A</strong>.",
        ],
        "faq": [
            ("How do I check if a video is HEVC?", "On a Mac, select it, choose <strong>File › Get Info</strong> and look at the codecs under More Info."),
            ("Will the MP4 play on Windows without installing anything?", f"Yes. It’s H.264 with AAC sound, both on <a href=\"{MS_CODECS}\">Microsoft’s list of formats Windows 11 plays</a> out of the box."),
            ("Can I make Windows play HEVC instead?", f"Yes, with Microsoft’s <a href=\"{MS_HEVC}\">HEVC Video Extensions</a>, $0.99 in the US store in December 2026. That only fixes your own PC."),
            ("Does converting lose quality, or make the file bigger?", "It loses a little quality, same resolution. HEVC is smaller at equal quality, so the MP4 can be bigger. <strong>Compress to…</strong> shrinks it."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["mov-to-mp4-on-mac", "convert-video-to-mp4-on-mac", "compress-video-for-email-on-mac"],
    },
    {
        "slug": "convert-video-to-mp4-on-mac", "group": "Video and audio",
        "title": "Convert MKV, WebM, AVI to MP4 on Mac for free – YummyOrange",
        "desc": "Turn MKV, WebM, AVI, WMV and FLV videos into MP4 on a Mac: drag, press Shift, let go on MP4. Free, nothing uploaded. How VLC and HandBrake compare.",
        "h1": "Convert MKV, WebM or AVI to MP4 on a Mac",
        "short": "MKV, WebM, AVI, WMV, FLV and more to an H.264 MP4.",
        "tile": "Video to MP4",
        "updated": "2026-12-05",
        "figure_alt": "The Convert wheel open under a dragged MKV video, the pointer on MP4, with MOV, WebM, AVI, WMV, GIF, MP3, M4A and WMA around it.",
        "lede": "To convert MKV, WebM or AVI to MP4, drag the video, press <strong>⇧ Shift</strong> and let go on <strong>MP4</strong> in YummyOrange. You get an H.264 MP4 at the same resolution.",
        "how": "convert a video to MP4",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Drag one video or several and press <strong>⇧ Shift</strong>.",
            "Let go on <strong>MP4</strong>. “name.mp4” is saved beside each original.",
        ],
        "meme": [("Me", "QuickTime, open this MKV and WebM."), ("QuickTime Player", "I don’t open either."), ("YummyOrange", "Drag both. Two MP4s, same resolution.")],
        "ways_title": "Four ways on a Mac",
        "ways": [
            ("QuickTime Player", f"Comes with the Mac but can’t open MKV or WebM. <a href=\"{APPLE_MEDIA_WONT_PLAY}\">Apple’s advice</a>: find an app that can."),
            ("VLC", f"Free, open source. <strong>File › Convert / Stream…</strong>, pick <strong>Video - H.264 + MP3 (MP4)</strong>. <a href=\"{VLC_CONVERT}\">VideoLAN’s guide</a>."),
            ("HandBrake", f"Free, open source. MP4, MKV or WebM, with quality, crop, scale and subtitle settings. More steps. <a href=\"{HANDBRAKE_FEATURES}\">HandBrake’s features</a>."),
            ("YummyOrange", "Drag, <strong>⇧ Shift</strong>, <strong>MP4</strong>. H.264 MKVs are copied over, no loss; others become H.264. Several at once."),
        ],
        "more_title": "More a video can become",
        "more": [
            "<strong>MOV</strong> or <strong>MKV</strong>: H.264 with AAC, like the MP4.",
            "<strong>WebM</strong>: VP9 with Opus, for the web.",
            "<strong>AVI</strong> or <strong>WMV</strong>, for old players.",
            "<strong>GIF</strong>: 12 frames a second, up to 720 pixels wide.",
        ],
        "faq": [
            ("Which videos can it turn into MP4?", "MKV, WebM, AVI, WMV, FLV, MPG, M4V, 3GP, MOV, VOB, TS, MTS and M2TS. AV1 needs an M3 Mac or later, or full ffmpeg."),
            ("Does it re-encode, or just change the container?", "H.264 with AAC sound, common in MKV, is copied into the MP4: seconds, no loss. HEVC, VP9, AV1 and others are re-encoded."),
            ("Are subtitles and extra audio tracks kept?", "Text subtitles (SRT, ASS, WebVTT) are kept. Every sound track when copied, the first when re-encoded. Picture subtitles (PGS, DVD) are left out."),
            ("Are the resolution and frame rate kept?", "Yes. To shrink it, <strong>⌘ Command</strong> › <strong>Compress</strong> (at most 1080p) or <strong>Compress to…</strong> a size in MB."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["mov-to-mp4-on-mac", "iphone-video-wont-play-on-windows", "compress-files-on-mac"],
    },
    {
        "slug": "compress-files-on-mac", "group": "Video and audio",
        "title": "Compress PDFs, photos and videos on Mac for free – YummyOrange",
        "desc": "Make PDFs, images, videos and audio smaller on your Mac, or shrink them to a size in MB for an email limit. Drag, press Command, drop on Compress. Free and open source.",
        "h1": "Compress files on a Mac",
        "short": "Smaller PDFs, photos, videos and sounds, or a target size in MB.",
        "lede": "To compress a PDF, photo or video on a Mac, drag it, press <strong>⌘ Command</strong> and let go on <strong>Compress</strong>, or <strong>Compress to…</strong> a size in MB.",
        "how": "compress a file",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Drag a PDF, image, video or sound and press <strong>⌘ Command</strong>.",
            "Let go on <strong>Compress</strong>, or <strong>Compress to…</strong> and type a size.",
            "The smaller copy is saved beside the original.",
        ],
        "ways": [
            ("Preview, for PDFs", f"<strong>File › Export</strong>, Quartz Filter <strong>Reduce File Size</strong>. No size to aim at. <a href=\"{APPLE_PREVIEW_REDUCE}\">Apple’s guide</a>."),
            ("Finder, for photos", f"Control-click › <strong>Quick Actions › Convert Image</strong>, pick a smaller size. <a href=\"{APPLE_CONVERT_IMAGE}\">Apple’s guide</a>."),
            ("QuickTime Player, for video", f"<strong>File › Export As › 720p</strong> or <strong>480p</strong>. No size in MB to aim at. <a href=\"{APPLE_QT_EXPORT}\">Apple’s guide</a>."),
        ],
        "ways_title": "Built-in ways on a Mac",
        "meme": [("Me", "PDF, photos, a video. All too big."), ("Me", "Three different apps, then?"), ("YummyOrange", "One wheel. ⌘ Command, let go on Compress.")],
        "more_title": "What can be compressed",
        "more": [
            "<strong>PDFs</strong>, <strong>video</strong> and <strong>sound</strong>: Compress and Compress to….",
            "<strong>Images</strong>: those two, plus Half Size and Resize….",
            "<strong>Folders</strong>: ZIP, TAR or GZIP on the <strong>⇧ Shift</strong> wheel.",
            "Or <strong>Zip</strong> on the <strong>⌥ Option</strong> wheel.",
        ],
        "faq": [
            ("Can it make a file fit an email limit?", "Yes. <strong>Compress to…</strong> makes the copy fit the MB you type. Guides: <a href=\"compress-video-for-email-on-mac\">video for email</a>, <a href=\"compress-video-for-discord-on-mac\">Discord</a>, <a href=\"compress-pdf-to-1mb-on-mac\">PDF under 1 MB</a>."),
            ("Is anything uploaded?", "No. It all happens on your Mac."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["compress-video-for-email-on-mac", "compress-pdf-to-1mb-on-mac", "reduce-screen-recording-size-on-mac"],
    },
    {
        "slug": "compress-video-for-email-on-mac", "group": "Video and audio",
        "title": "Video too large to email on Mac? 5 ways – YummyOrange",
        "desc": "Email a video that’s too big from a Mac: send it with Mail Drop or a link, or make a copy under the limit. Gmail, Outlook, iCloud and Yahoo limits.",
        "h1": "Email a video that’s too large on a Mac",
        "short": "Mail Drop, a link, or a copy that fits the limit in MB.",
        "tile": "Video for email",
        "updated": "2026-12-05",
        "figure_alt": "The Tools wheel open under a dragged video, the pointer on Compress To, with Compress, Trim, Split, Mute and the other video tools around it.",
        "lede": "To email a video that’s too large, shrink a copy under the limit: drag it, press <strong>⌘ Command</strong>, let go on <strong>Compress to…</strong>. Or use Mail Drop.",
        "how": "make a video small enough to email",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Drag the video and press <strong>⌘ Command</strong>.",
            "Let go on <strong>Compress to…</strong>.",
            "Type <strong>20</strong> for a 25 MB limit. Click <strong>Compress</strong>.",
            "Attach “name compressed.mp4”, made on your Mac beside the original.",
        ],
        "meme": [("Me", "Can I email this 300 MB video?"), ("Gmail", "25 MB. Over that, it’s a Drive link."), ("YummyOrange", "Compress to… 20. Never bigger than that.")],
        "table_title": "Email attachment limits in December 2026", "table_html": True,
        "table_head": ("Email", "Most it takes"),
        "table": [
            (f"<a href=\"{GMAIL_LIMITS}\">Gmail</a> (personal)", "25 MB; over that, a Google Drive link"),
            (f"<a href=\"{OUTLOOK_LIMITS}\">Outlook.com</a>", "25 MB; up to 2 GB shared from OneDrive"),
            (f"<a href=\"{ICLOUD_MAIL_LIMITS}\">iCloud Mail</a>", "20 MB; up to 5 GB with Mail Drop"),
            (f"<a href=\"{YAHOO_LIMITS}\">Yahoo Mail</a>", "25 MB for all attachments"),
            (f"<a href=\"{MAIL_DROP_LIMITS}\">Mail Drop</a>", "5 GB, kept 30 days; Apple Mail, signed in to your Apple Account"),
        ],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Mail Drop", f"In Apple Mail, attach and send. Up to 5 GB, kept 30 days. <a href=\"{APPLE_MAIL_DROP}\">Apple’s guide</a>."),
            ("A shared link", f"In iCloud Drive, click Share › <strong>Share a Link</strong>. Full quality, any email app. <a href=\"{APPLE_ICLOUD_SHARE}\">Apple’s guide</a>."),
            ("QuickTime Player", f"<strong>File › Export As › 720p</strong> or <strong>480p</strong>. No MB target; check the size after. <a href=\"{APPLE_QT_EXPORT}\">Apple’s guide</a>."),
            ("Finder", f"Built in. Control-click › <strong>Services › Encode Selected Video Files</strong>, pick a smaller setting. <a href=\"{APPLE_ENCODE_FINDER}\">Apple’s tips</a>."),
        ],
        "more_title": "More ways to shrink a video",
        "more": [
            "<strong>Compress</strong>: no size to aim for, at most 1080p.",
            "<strong>Trim…</strong>: a shorter video looks better at the same size.",
            "<strong>Split…</strong>: a long video in parts, one per email.",
            "<strong>Mute</strong> drops the sound.",
        ],
        "faq": [
            ("Why does Mail offer Mail Drop?", "The message is over your provider’s limit. Mail Drop sends it through iCloud instead, and it doesn’t count against your iCloud storage."),
            ("Will the compressed video look worse?", "A long video in few MB looks softer. The frame shrinks only if it must; the frame rate stays. Trim first."),
            ("What if it can’t get small enough?", "It says “Couldn’t get this below 20 MB” and how small it got, and saves nothing. Trim, split or send a link."),
            ("Can I compress several videos for one email?", "Yes. Each gets at most the size you type, so split the limit: 6 MB each for three, aiming at 20."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["compress-video-for-discord-on-mac", "reduce-screen-recording-size-on-mac", "compress-files-on-mac"],
    },
    {
        "slug": "compress-video-for-discord-on-mac", "group": "Video and audio",
        "title": "Compress video for Discord on Mac (20 MB) – YummyOrange",
        "desc": "Discord file too large? Make a video fit Discord’s 20 MB upload limit on a Mac: type 19 in Compress to… for an MP4 under it. Nitro and links too.",
        "h1": "Compress a video for Discord on a Mac",
        "short": "An MP4 under Discord’s upload limit, without uploading it anywhere.",
        "tile": "Video for Discord",
        "updated": "2026-12-05",
        "figure_alt": "The Tools wheel open under a dragged video clip, the pointer on Compress To, with Compress, Trim, Split and the other video tools around it.",
        "lede": f"To get a video under Discord’s <a href=\"{DISCORD_FILES}\">20 MB limit</a> (no Nitro, December 2026), drag it, press <strong>⌘ Command</strong>, let go on <strong>Compress to…</strong> and type 19.",
        "how": "compress a video for Discord",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Drag the video and press <strong>⌘ Command</strong>.",
            "Let go on <strong>Compress to…</strong>, type <strong>19</strong> (49 with Nitro Basic).",
            "Click <strong>Compress</strong>. Drag “name compressed.mp4” into Discord.",
        ],
        "meme": [("Me", "Sending my 60 MB clip."), ("Discord", "Too large. 20 MB without Nitro."), ("Me", "Not buying Nitro for one clip."), ("YummyOrange", "Compress to… 19. Never over that.")],
        "ways_title": "Other ways",
        "ways": [
            ("QuickTime Player", f"<strong>File › Export As › 720p</strong> or <strong>480p</strong>. No size target; check the size. <a href=\"{APPLE_QT_EXPORT}\">Apple’s guide</a>."),
            ("A cloud link", "Share an iCloud Drive or Google Drive link. Full quality, but it opens outside Discord."),
            ("Nitro", f"Paid. In December 2026, 50 MB with Nitro Basic, up to 1 GB with Nitro. <a href=\"{DISCORD_FILES}\">Discord’s FAQ</a>."),
            ("A website", "Works in any browser, but many upload your video. Check first for anything private."),
        ],
        "more_title": "More for clips you share",
        "more": [
            "<strong>Trim…</strong> to the moment: better quality at the same size.",
            "<strong>Split…</strong> a long video into parts that each fit.",
            "<strong>Crop…</strong>, <strong>Speed…</strong> and <strong>Mute</strong>.",
            "<strong>⇧ Shift</strong> › <strong>GIF</strong> for a short loop.",
        ],
        "faq": [
            ("What is Discord’s file size limit?", f"In December 2026, <a href=\"{DISCORD_FILES}\">Discord’s FAQ</a> says 20 MB without Nitro, 50 MB with Nitro Basic, up to 1 GB with Nitro."),
            ("Why type 19 and not 20?", "YummyOrange never goes over the number you type, counting 1 MB as 1,000,000 bytes. Discord doesn’t say how it counts."),
            ("Discord says my file is too large, but my phone used to send it. Why?", f"Discord now checks size before compressing, on mobile too. <a href=\"{DISCORD_FILES}\">Its FAQ</a>: Android users may hit the limit more often."),
            ("What if it can’t fit?", "It says “Couldn’t get this below 19 MB” and how small it got, and saves nothing. Trim, split or share a link."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["compress-video-for-email-on-mac", "reduce-screen-recording-size-on-mac", "trim-video-on-mac"],
    },
    {
        "slug": "reduce-screen-recording-size-on-mac", "group": "Video and audio",
        "title": "Screen recording too big on Mac? 4 ways – YummyOrange",
        "desc": "Make a Mac screen recording smaller: trim the dead start and end, export at 1080p or 720p, or compress to a size in MB. Built-in ways and a free app.",
        "h1": "Make a screen recording smaller on a Mac",
        "short": "Trim the dead ends, lower the resolution, or fit a size in MB.",
        "tile": "Smaller screen recordings",
        "updated": "2026-12-05",
        "figure_alt": "The Tools wheel open under a dragged screen recording, the pointer on Compress, with Compress To, Trim, Crop and the other video tools around it.",
        "lede": "To make a screen recording smaller on a Mac, trim the dead start and end, then compress it: an MP4 at most 1080p, or a size in MB.",
        "how": "make a screen recording smaller",
        "steps": [
            "Drag the recording, press <strong>⌘ Command</strong>, let go on <strong>Trim…</strong>.",
            "Set the start and end with <strong>I</strong> and <strong>O</strong>, then save.",
            "Drag the trimmed copy, press <strong>⌘ Command</strong>, let go on <strong>Compress</strong>.",
            "Or let go on <strong>Compress to…</strong> and type a size in MB.",
            "The smaller MP4 is saved beside it; the original is unchanged.",
        ],
        "meme": [
            ("Me", "Why is my screen recording so big?"),
            ("Screenshot app", "Apple doesn’t publish my bitrate."),
            ("Me", "The last bit is me finding Stop."),
            ("YummyOrange", "Trim… it off. Then Compress."),
        ],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("QuickTime Player", f"Built in. <strong>Edit › Trim</strong>, then <strong>File › Export As › 720p</strong> for a <a href=\"{APPLE_QT_EXPORT}\">smaller .mov</a>."),
            ("Finder", f"Built in. Control-click › <strong>Services › Encode Selected Video Files</strong>, pick a lower resolution (<a href=\"{APPLE_ENCODE_FINDER}\">Apple’s tips</a>)."),
            ("Record less", f"Built in. <strong>⇧⌘5</strong> › <strong>Record Selected Portion</strong>, and stop as soon as you’re done (<a href=\"{APPLE_SCREEN_RECORDING}\">Apple’s guide</a>)."),
        ],
        "more_title": "More for screen recordings",
        "more": [
            "<strong>Crop…</strong> keeps only the part of the screen that matters.",
            "<strong>Mute</strong> drops the sound if you recorded no voice.",
            "<strong>Redact…</strong> blurs or blacks out a name or password.",
            "<strong>Snapshot…</strong> saves an exact frame as a picture.",
        ],
        "faq": [
            ("Why are Mac screen recordings so big?", f"Apple doesn’t publish the bitrate. Recordings are .mov files (<a href=\"{APPLE_SCREEN_RECORDING}\">Apple’s guide</a>). What you can change is the length and the resolution."),
            ("Should I trim or compress first?", "Trim first. <strong>Compress to…</strong> shares the size over the length, so a shorter recording looks sharper."),
            ("Will the text stay readable?", "<strong>Compress</strong> keeps up to 1080 pixels on the shorter side. <strong>Compress to…</strong> shrinks the frame only if needed; then small text can blur."),
            ("Compress or Compress to…?", "<strong>Compress</strong>: an H.264 MP4, at most 1080p, sound 128 kb/s or less, kept only if smaller. <strong>Compress to…</strong>: the size you type, never bigger."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["trim-video-on-mac", "compress-video-for-email-on-mac", "compress-video-for-discord-on-mac"],
    },
    {
        "slug": "trim-video-on-mac", "group": "Video and audio",
        "title": "Cut or trim a video on Mac for free – YummyOrange",
        "desc": "Trim a video or sound on your Mac with in and out handles, frame-accurate, in the file’s own format. Split, merge, crop or speed up too. Free, open source.",
        "h1": "Cut or trim a video on a Mac",
        "short": "Frame-accurate cuts in the file’s own format; split and merge too.",
        "lede": "To cut or trim a video on a Mac, drag it, press <strong>⌘ Command</strong> and let go on <strong>Trim…</strong>. Frame-accurate cuts, in the file’s own format, saved beside the original.",
        "how": "cut or trim a video",
        "steps": [
            "Drag the video or sound file and press <strong>⌘ Command</strong>.",
            "Let go on <strong>Trim…</strong>.",
            "Move the in and out handles on the film strip.",
            "Save. The trimmed copy is saved beside the original.",
        ],
        "ways": [
            ("QuickTime Player", f"Built in. <strong>Edit › Trim</strong>, then drag the yellow handles (<a href=\"{APPLE_QT_TRIM}\">Apple’s guide</a>). Fine for a quick cut."),
            ("Photos", f"Built in. Trims the start and end of a video (<a href=\"{PHOTOS_VIDEO}\">Apple’s guide</a>)."),
            ("ffmpeg in Terminal", f"<a href=\"{FFMPEG_STREAMCOPY}\">Stream copy</a> cuts with no loss, but only on key frames, so not to the exact frame."),
        ],
        "ways_title": "Other ways on a Mac",
        "meme": [
            ("Me", "Can you cut off the first bit?"),
            ("YummyOrange", "To the exact frame?"),
            ("Me", "…You can do that?"),
            ("YummyOrange", "Frame-accurate. Same format. Original kept."),
        ],
        "more_title": "More video editing",
        "more": [
            "<a href=\"split-video-into-parts-on-mac\"><strong>Split…</strong></a> saves each part as its own file.",
            "<strong>Merge</strong> joins videos or sounds in the order dropped.",
            "<strong>Redact…</strong> <a href=\"blur-part-of-video-on-mac\">blurs part of the picture</a>; <strong>Bleep…</strong> <a href=\"bleep-out-words-in-video-on-mac\">covers words</a>.",
            "Also <a href=\"crop-video-on-mac\"><strong>Crop…</strong></a>, <a href=\"speed-up-video-on-mac\"><strong>Speed…</strong></a> (0.25× to 4×), <strong>Mute</strong> and <strong>Snapshot…</strong>.",
        ],
        "faq": [
            ("How do I cut an MP4 on a Mac?", "Drag the MP4, press <strong>⌘ Command</strong>, let go on <strong>Trim…</strong>, move the handles and save. The copy stays an MP4."),
            ("Is the cut exact?", "Yes. Trim cuts on the exact frame, in the file’s own format."),
            ("Does it work for audio?", "Yes. Sound files open with a waveform instead of a film strip."),
            ("Where is the trimmed copy saved?", "Beside the original, as a new file. The original stays as it was."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["crop-video-on-mac", "speed-up-video-on-mac", "split-video-into-parts-on-mac"],
    },
    {
        # A claude-blog article only (blog/trim-audio-on-mac), added from the keyword map (7 Dec 2026). Its tile still was drawn by the release app's --snapshot.
        "slug": "trim-audio-on-mac", "group": "Video and audio",
        "title": "MP3 cutter for Mac: trim audio files for free",
        "desc": "Trim an MP3, M4A or WAV on a Mac with Quick Look, QuickTime or one drag in a free app that keeps MP3 as MP3. Exact cuts, nothing uploaded.",
        "h1": "Trim an MP3 or audio file on a Mac",
        "tile": "Trim audio",
        "updated": "2026-12-07",
        "related": ["trim-video-on-mac", "m4a-to-mp3-on-mac", "split-video-into-parts-on-mac"],
    },
    {
        "slug": "split-video-into-parts-on-mac", "group": "Video and audio",
        "title": "Split a video into parts on Mac for free – YummyOrange",
        "desc": "Split a video into parts on a Mac at the frames you choose, or evenly: 2 to 5 equal parts, or a part every 10 s, 30 s or minute. Each part is its own file.",
        "h1": "Split a video into parts on a Mac",
        "short": "At the frames you choose, or evenly; each part is its own file.",
        "tile": "Split a video",
        "updated": "2026-12-05",
        "figure_alt": "The Split window for a sample video: the picture above a timeline cut into three numbered parts, 3 parts, the shortest 4.00 s.",
        "lede": "To split a video into parts on a Mac, drag it, press <strong>⌘ Command</strong> and let go on <strong>Split…</strong>. Each part is saved as its own file.",
        "how": "split a video into parts",
        "steps": [
            "Drag the video, press <strong>⌘ Command</strong>, let go on <strong>Split…</strong>.",
            "At each new part’s start, press <strong>⌘B</strong> or click the scissors.",
            "Or open <strong>Split Evenly</strong>: 2 to 5 equal parts, or fixed lengths.",
            "<strong>Save</strong> writes “name part 1.mp4”, “name part 2.mp4”… beside it.",
        ],
        "meme": [
            ("Me", "Split this into parts, one file each."),
            ("QuickTime Player", "Sure. Delete the other parts, save. Repeat."),
            ("YummyOrange", "One Save. Every part, its own file."),
        ],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("QuickTime Player", f"Built in. <strong>Edit › Split Clip</strong>. It <a href=\"{QT_SPLIT}\">saves one file</a>; to keep a part, delete the rest."),
            ("Photos", f"Built in. Only trims start and end; duplicate the video and trim each copy (<a href=\"{PHOTOS_VIDEO}\">Apple’s guide</a>)."),
            ("iMovie", f"<strong>Modify › Split Clip</strong> cuts inside a project, but it <a href=\"{IMOVIE_EXPORT}\">exports one item at a time</a>."),
            ("ffmpeg in Terminal", f"<code>-c copy -f segment</code> splits without re-encoding, but <a href=\"{FFMPEG_SEGMENT}\">only on key frames</a>, so lengths are approximate."),
        ],
        "more_title": "More you can do with a video",
        "more": [
            "<strong>Trim…</strong> keeps one stretch, on the exact frame.",
            "<strong>Merge</strong> joins videos or sounds into one file.",
            "<strong>Compress to…</strong> fits a part to a size in MB.",
        ],
        "faq": [
            ("How do I split a video into 60-second clips?", "Use <strong>Split Evenly</strong> › <strong>Every Minute</strong>. The last part is what remains; a leftover under half a second joins it."),
            ("Does splitting a video lose quality?", "A part starting on a key frame keeps its picture exactly. Others are re-encoded in the video’s own format. The sound is re-encoded."),
            ("Can I split an audio file?", "Yes. MP3, M4A, WAV and other sound files open with a waveform, and each part keeps the format."),
            ("How many parts can it make?", "Up to 100, each at least one frame long. <strong>Split Evenly</strong> choices that would break that are greyed out."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["trim-video-on-mac", "compress-video-for-email-on-mac", "bleep-out-words-in-video-on-mac"],
    },
    {
        # A claude-blog article only (blog/merge-videos-on-mac), added from the keyword map (7 Dec 2026). Its tile still was drawn by the release app's --snapshot.
        "slug": "merge-videos-on-mac", "group": "Video and audio",
        "title": "Merge videos on Mac: combine clips into one",
        "desc": "Merge videos on a Mac with QuickTime, iMovie or one drag in a free app. Matching clips join without re-encoding the picture. Nothing uploaded.",
        "h1": "Merge videos on a Mac",
        "tile": "Merge videos",
        "updated": "2026-12-07",
        "related": ["split-video-into-parts-on-mac", "trim-video-on-mac", "compress-video-for-email-on-mac"],
    },
    {
        "slug": "bleep-out-words-in-video-on-mac", "group": "Video and audio",
        "title": "Bleep out words in a video on Mac: 5 ways – YummyOrange",
        "desc": "Bleep out swear words or names in a video or podcast on a Mac: mark each word and cover it with a 1 kHz tone or silence. The picture stays untouched.",
        "h1": "Bleep out words in a video on a Mac",
        "short": "Cover words with a tone or silence; the picture is left as it is.",
        "tile": "Bleep out words",
        "updated": "2026-12-05",
        "figure_alt": "The Bleep window for a sample video, Tone chosen: the picture above a waveform with one word marked, 1 bleep, 0.44 s.",
        "lede": "To bleep out words in a video on a Mac, mark each word by hand in YummyOrange’s <strong>Bleep…</strong>. A 1 kHz tone or silence covers it.",
        "how": "bleep out words in a video",
        "steps": [
            "Drag the video, press <strong>⌘ Command</strong>, let go on <strong>Bleep…</strong>.",
            "Play with <strong>Space</strong>. Drag across each word, or press <strong>I</strong> and <strong>O</strong>.",
            "Choose <strong>Tone</strong> or <strong>Silence</strong>, then play it back to check.",
            "Click <strong>Save</strong>. “name bleeped.mp4” appears beside the original.",
        ],
        "meme": [
            ("Me", "Bleep the swear words, please."),
            ("YummyOrange", "Which ones? I don’t listen for words."),
            ("Me", "Fine. Marked them on the waveform."),
            ("YummyOrange", "1 kHz tone. Picture copied as it is."),
        ],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("iMovie", f"No bleep button. Hold R, drag across the word, pull the <a href=\"{IMOVIE_VOLUME}\">volume line</a> down."),
            ("GarageBand", f"Split out the word’s sound and delete it. Then <strong>Export Audio to Movie</strong> (<a href=\"{GARAGEBAND_MOVIE}\">Apple’s guide</a>)."),
            ("Final Cut Pro", f"Range-select the word, <strong>Modify › Adjust Volume › Silence (–∞)</strong>. <a href=\"{FCP}\">$299.99 or Apple Creator Studio</a> in December 2026."),
            ("Audacity", f"Free, sound only, so take a video’s sound out first. Then <strong>Generate › Tone</strong> or <strong>Silence</strong> (<a href=\"{AUDACITY_GENERATORS}\">guide</a>)."),
        ],
        "more_title": "More for the sound",
        "more": [
            "<strong>Mute</strong> drops all the sound; <strong>Normalize</strong> evens out loudness.",
            "<strong>Trim…</strong> and <strong>Split…</strong> cut on the exact frame.",
            "<strong>Redact…</strong> blurs a face or a name in the picture.",
        ],
        "faq": [
            ("Can it find the swear words for me?", "No. You mark each word yourself. The waveform shows the speech, and <strong>⌘ +</strong> zooms in to set the edges closely. Play it back to check."),
            ("What does the bleep sound like?", "A steady 1 kHz tone at about speech loudness (peak −10.5 dBFS), starting without a click. Or choose <strong>Silence</strong>."),
            ("Is the video re-encoded?", "No. The picture is copied as it is, except rare old videos like early FLVs. Only the sound is re-encoded, at about its bit rate."),
            ("Can I bleep a podcast or audio file?", "Yes. MP3, M4A and WAV open with the waveform alone, and the copy keeps their format."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["blur-part-of-video-on-mac", "video-to-mp3-on-mac", "remove-audio-from-video-on-mac"],
    },
    {
        "slug": "blur-part-of-video-on-mac", "group": "Video and audio",
        "title": "Blur part of a video or a face on Mac, free – YummyOrange",
        "desc": "Blur, pixelate or black out a face, name or number plate in a video on a Mac, for the time you choose. Plus what iMovie and Final Cut Pro can do.",
        "h1": "Blur part of a video on a Mac",
        "short": "Blur, pixelate or black out boxes, each for its own stretch of time.",
        "tile": "Blur part of a video",
        "updated": "2026-12-05",
        "figure_alt": "The Redact window for a sample video: a blurred box over a name and phone number in the corner of the picture, set to Blur for the whole clip.",
        "lede": "To blur part of a video on a Mac, drag a box over it in YummyOrange’s <strong>Redact…</strong>. The box stays put: it doesn’t follow a moving face.",
        "how": "blur part of a video",
        "steps": [
            "Drag the video, press <strong>⌘ Command</strong>, let go on <strong>Redact…</strong>.",
            "Drag a box over the face, name or number plate.",
            "Under <strong>Style</strong>, choose <strong>Blur</strong>, <strong>Pixelate</strong> or <strong>Black</strong>.",
            "A box covers the whole clip until you press <strong>I</strong> and <strong>O</strong>.",
            "Click <strong>Save</strong>. “name redacted.mp4” appears beside the original.",
        ],
        "meme": [
            ("Me", "Blur his face. He keeps moving."),
            ("YummyOrange", "My boxes stay put. No tracking."),
            ("Me", "So what do I do?"),
            ("YummyOrange", "One box per stretch. Or one big box."),
        ],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Photos", f"Built in, but its filters change the whole video; <a href=\"{PHOTOS_VIDEO}\">Apple’s guide</a> lists no spot blur."),
            ("iMovie", f"Filters change the whole picture. Workaround: cover the spot with an image as <a href=\"{IMOVIE_PIP}\">picture in picture</a>."),
            ("Final Cut Pro", f"Its object tracker makes a blur follow a moving face. <a href=\"{FCP}\">$299.99 or Apple Creator Studio</a> in December 2026."),
            ("DaVinci Resolve", f"Has a free version; its Color page tracks a shape over a face. <a href=\"{RESOLVE}\">Studio</a>: $295 in December 2026."),
        ],
        "more_title": "More ways to hide things",
        "more": [
            "Photos too, with <strong>Find Faces</strong> and <strong>Find Text</strong>.",
            "<strong>Bleep…</strong> covers a name said aloud.",
            "<strong>Crop…</strong> keeps only the part you want.",
        ],
        "faq": [
            ("Does the blur follow a moving face?", "No, there’s no tracking. Use several boxes, each for its own stretch, or one big box. Final Cut Pro and DaVinci Resolve can track."),
            ("Blur, Pixelate or Black: which should I use?", "Black leaves nothing to see, which suits names and numbers. Pixelate makes whatever fills the box at most eight blocks across."),
            ("Does redacting lower the quality?", "A little: the picture is re-encoded (MP4, MOV and MKV as H.264, WebM as VP9). Sound is copied as it is in those formats."),
            ("How many boxes can I add?", "Up to 64 per save, each with its own style, place and time. For more, save, then redact the copy."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["crop-video-on-mac", "bleep-out-words-in-video-on-mac", "trim-video-on-mac"],
    },
    {
        "slug": "video-to-mp3-on-mac", "group": "Video and audio",
        "title": "Video to MP3 on Mac: extract audio for free – YummyOrange",
        "desc": "Take the sound out of a video on your Mac as MP3, M4A or WAV: drag it, press Shift, let go on MP3. Works for YouTube, Instagram and TikTok links too. Free.",
        "h1": "Convert video to audio (MP3) on a Mac",
        "short": "The sound of any video, or of a post you have a link to.",
        "lede": "To convert a video, such as an MP4, to MP3 audio on a Mac, drag it, press <strong>⇧ Shift</strong> and let go on <strong>MP3</strong>. The MP3 is saved next to the video.",
        "how": "convert a video to MP3 audio",
        "steps": [
            "Drag the video and press <strong>⇧ Shift</strong>.",
            "Let go on <strong>MP3</strong>, or on <strong>M4A</strong> or <strong>WMA</strong>.",
            "The sound is saved beside the video.",
        ],
        "ways": [
            ("MP3", "<strong>⇧ Shift</strong> › <strong>MP3</strong>. For players that need an MP3."),
            ("Extract Audio", "<strong>⌘ Command</strong> › <strong>Extract Audio</strong>. Copies the sound out without re-encoding when it can."),
            ("From a link", "Drag a YouTube, X, Instagram, TikTok or Threads address out of the browser, then <strong>⇧ Shift</strong> › <strong>MP3</strong>."),
        ],
        "ways_title": "Three ways to get the sound",
        "meme": [
            ("Me", "I only want the sound from this video."),
            ("YummyOrange", "As MP3, or copied out as it is?"),
            ("Me", "As it is. Possible?"),
            ("YummyOrange", "Extract Audio. No re-encode when it can."),
        ],
        "more_title": "More for the sound",
        "more": [
            "Link guides: <a href=\"download-x-twitter-videos-on-mac\">X</a>, <a href=\"download-instagram-videos-on-mac\">Instagram</a>, <a href=\"download-tiktok-videos-on-mac\">TikTok</a>, <a href=\"download-threads-videos-on-mac\">Threads</a>.",
            "Links also save as <strong>M4A</strong> or <strong>WAV</strong>.",
            "Converts between MP3, M4A, WAV, FLAC, OGG, Opus, AIFF, WMA.",
        ],
        "faq": [
            ("Which is better, MP3 or Extract Audio?", "Extract Audio copies AAC sound (most MP4 and MOV videos) into an M4A, nothing lost; other sound becomes MP3. The MP3 petal always makes MP3."),
            ("Can I fix the loudness or make it mono?", "Yes. <strong>Normalize</strong> evens out the loudness; <strong>Channels…</strong> makes it mono or stereo, or swaps sides."),
            ("How do I convert MP4 to MP3 on a MacBook?", "The same way: drag the MP4, press <strong>⇧ Shift</strong>, let go on <strong>MP3</strong>. Any Mac with Apple silicon and macOS 13 or later."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["download-videos-from-links-on-mac", "m4a-to-mp3-on-mac", "trim-video-on-mac"],
    },
    {
        "slug": "download-videos-from-links-on-mac", "group": "Saving videos from links",
        "title": "Download YouTube, X and Threads videos on Mac – YummyOrange",
        "desc": "Save a video from YouTube, X (Twitter) or Threads on your Mac: drag its address out of the browser, press Shift, let go on MP4 or MP3. Free, open source.",
        "h1": "Save videos from YouTube, X and Threads on a Mac",
        "short": "Any supported link as MP4, MP3, M4A or WAV.",
        "lede": "Save a YouTube, X, Instagram, TikTok or Threads video on a Mac: drag its address out of the browser, press <strong>⇧ Shift</strong>, let go on <strong>MP4</strong> or <strong>MP3</strong>.",
        "how": "save a video from a link",
        "steps": [
            "Open the video or post in your browser.",
            "Drag out its address, or a link or thumbnail on a page.",
            "Press <strong>⇧ Shift</strong>. The Convert wheel opens.",
            "Let go on <strong>MP4</strong>, <strong>MP3</strong>, <strong>M4A</strong> or <strong>WAV</strong>. It lands in Downloads.",
        ],
        "ways": [
            ("YouTube", "Videos, Shorts, live and youtu.be links. Its terms allow downloads only where YouTube offers them."),
            ("X (Twitter)", "x.com and twitter.com posts with a video. See <a href=\"download-x-twitter-videos-on-mac\">saving X videos</a>."),
            ("Threads", "threads.com and threads.net posts; nothing extra needed. See <a href=\"download-threads-videos-on-mac\">saving Threads videos</a>."),
            ("Instagram", "See <a href=\"download-instagram-videos-on-mac\">saving Instagram videos</a>."),
            ("TikTok", "See <a href=\"download-tiktok-videos-on-mac\">saving TikTok videos</a>."),
        ],
        "ways_title": "Which links work",
        "meme": [("Me", "Save this video, please."), ("Address bar", "I only have a link."), ("YummyOrange", "That’s enough. MP4 in Downloads.")],
        "more_title": "Good to know",
        "more": LINK_NOTES,
        "faq": [
            ("Can I save a YouTube video as MP3?", "Yes. Drag its address, press <strong>⇧ Shift</strong> and let go on <strong>MP3</strong>."),
            ("Where does the file go?", "Into Downloads, named after the post. It also shows on YummyOrange’s shelf or Clothesline."),
            ("Which browsers work for posts that need a sign-in?", "Chrome, Edge, Firefox, Brave, Vivaldi or Opera. YummyOrange asks each time before using your sign-in."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["download-x-twitter-videos-on-mac", "download-threads-videos-on-mac", "download-instagram-videos-on-mac"],
    },
    {
        "slug": "download-instagram-videos-on-mac", "group": "Saving videos from links",
        "title": "Download Instagram Reels and videos on Mac – YummyOrange",
        "desc": "Save an Instagram Reel or video on your Mac: drag its address out of the browser, press Shift, let go on MP4 or MP3. Saved to Downloads. Free, open source.",
        "h1": "Save Instagram videos on a Mac",
        "short": "Reels and video posts as MP4, or just their sound as MP3.",
        "lede": "To save an Instagram Reel or video on a Mac, drag its address out of the browser, press <strong>⇧ Shift</strong> and let go on <strong>MP4</strong>, or <strong>MP3</strong> for the sound.",
        "how": "save an Instagram video",
        "steps": [
            "Open the Reel or post in any browser.",
            "Drag the address out of the address bar.",
            "Press <strong>⇧ Shift</strong>. The Convert wheel opens.",
            "Let go on <strong>MP4</strong>. It lands in Downloads, named after the post.",
        ],
        "ways": [
            ("Screen recording", f"Built in: <strong>⇧⌘5</strong>, play the post. Any video, but real time; sound only via a mic. <a href=\"{APPLE_SCREEN_RECORDING_GUIDE}\">Apple’s guide</a>."),
            ("YummyOrange", "Drag the address, press <strong>⇧ Shift</strong>, let go on <strong>MP4</strong>. Or MP3, M4A, WAV for the sound."),
            ("Downloader websites", "Paste the link into one. Nothing to install, but usually ads, and a stranger’s site fetches the video."),
        ],
        "ways_title": "Three ways to save it",
        "meme": [("Me", "I only want this Reel’s sound."), ("Reel", "I’m a video. Package deal."), ("YummyOrange", "Let go on MP3. Sound only.")],
        "more_title": "Good to know",
        "more": LINK_NOTES,
        "faq": [
            ("Does it work with Reels?", "Yes: Reels, video posts and IGTV links (instagram.com/reel/…, /p/…, /tv/…)."),
            ("Can I get just the audio?", "Yes. Let go on MP3, M4A or WAV instead of MP4."),
            ("Do I need an Instagram account?", "Not for public posts. For sign-in-only posts it asks, then uses your browser’s sign-in: Chrome, Edge, Firefox, Brave, Vivaldi or Opera."),
            ("What if a post has several videos?", "It saves the first one."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["download-tiktok-videos-on-mac", "download-videos-from-links-on-mac", "video-to-mp3-on-mac"],
    },
    {
        "slug": "download-tiktok-videos-on-mac", "group": "Saving videos from links",
        "title": "Download TikTok videos on Mac (MP4 or MP3) – YummyOrange",
        "desc": "Save a TikTok video on your Mac: drag its address out of the browser, press Shift, let go on MP4 or MP3. Short vm.tiktok.com links work too. Free and open source.",
        "h1": "Save TikTok videos on a Mac",
        "short": "TikTok videos as MP4, or their sound as MP3.",
        "lede": "To save a TikTok video on a Mac, drag its address out of the browser, press <strong>⇧ Shift</strong> and let go on <strong>MP4</strong>, or <strong>MP3</strong> for the sound.",
        "how": "save a TikTok video",
        "steps": [
            "Open the video on tiktok.com.",
            "Drag the address out of the address bar.",
            "Press <strong>⇧ Shift</strong> and let go on <strong>MP4</strong> or <strong>MP3</strong>.",
            "The file appears in Downloads, named after the video.",
        ],
        "ways": [
            ("Screen recording", f"Built in: <strong>⇧⌘5</strong>, play the video. Any video, but real time; sound only via a mic. <a href=\"{APPLE_SCREEN_RECORDING_GUIDE}\">Apple’s guide</a>."),
            ("YummyOrange", "Drag the address, press <strong>⇧ Shift</strong>, let go on <strong>MP4</strong>. Or MP3, M4A, WAV for the sound."),
            ("Downloader websites", "Paste the link into one. Nothing to install, but usually ads, and a stranger’s site fetches the video."),
        ],
        "ways_title": "Three ways to save it",
        "meme": [("Me", "Can you save this TikTok?"), ("Short link", "I’m vm.tiktok.com. Good luck."), ("YummyOrange", "Short links work. MP4 in Downloads.")],
        "more_title": "Good to know",
        "more": LINK_NOTES,
        "faq": [
            ("Do short share links work?", "Yes: tiktok.com/@name/video/…, tiktok.com/t/…, vm.tiktok.com and vt.tiktok.com links."),
            ("Can I save only the sound?", "Yes. Let go on MP3, M4A or WAV."),
            ("Which browsers work for posts that need a sign-in?", "Chrome, Edge, Firefox, Brave, Vivaldi or Opera. YummyOrange asks each time before using your sign-in."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["download-instagram-videos-on-mac", "download-videos-from-links-on-mac", "video-to-mp3-on-mac"],
    },
    {
        "slug": "download-x-twitter-videos-on-mac", "group": "Saving videos from links",
        "title": "Download Twitter (X) videos on Mac (MP4, MP3) – YummyOrange",
        "desc": "Save a Twitter (X) video on your Mac: drag its address out of the browser, press Shift, let go on MP4 or MP3. No X Premium needed. Free and open source.",
        "h1": "Save X (Twitter) videos on a Mac",
        "short": "Videos from posts on X as MP4, or their sound as MP3.",
        "tile": "Save X videos",
        "updated": "2026-12-05",
        "figure_alt": "A post’s address dragged out of the browser’s address bar, the link wheel open with the pointer on MP4, and MP3, M4A and WAV around it.",
        "lede": "To download a Twitter (X) video on a Mac, drag the post’s address out of your browser, press <strong>⇧ Shift</strong>, let go on <strong>MP4</strong>. Public posts need no X account.",
        "how": "download a Twitter (X) video",
        "steps": [
            "Open the post on x.com in any browser.",
            "Drag the address out of the address bar.",
            "Press <strong>⇧ Shift</strong>. The Convert wheel opens.",
            "Let go on <strong>MP4</strong>, or <strong>MP3</strong> for sound. Saved in Downloads.",
        ],
        "meme": [("Me", "How do I download this X video?"), ("X", "Download video is for subscribers."), ("YummyOrange", "Public post? Drag the link. MP4.")],
        "ways_title": "Five ways to save it",
        "ways": [
            ("Screen recording", f"Built in: <strong>⇧⌘5</strong>, play the post. Any video, but real time; sound only via a mic. <a href=\"{APPLE_SCREEN_RECORDING_GUIDE}\">Apple’s guide</a>."),
            ("YummyOrange", "Drag, press <strong>⇧ Shift</strong>, let go on <strong>MP4</strong>. No subscription; MP3, M4A or WAV for the sound."),
            ("X’s Download video", f"Subscribers only: videos posted from 25 July 2023, if the poster allows, says <a href=\"{X_VIDEO_HELP}\">X’s help</a> in December 2026."),
            ("Your X archive", f"Your own videos: request your archive in X’s settings. A .zip; can take a few days. <a href=\"{X_ARCHIVE_HELP}\">X’s guide</a>."),
            ("Downloader websites", "Paste the link into one. Nothing to install, but usually ads, and a stranger’s site fetches the video."),
        ],
        "more_title": "Good to know",
        "more": LINK_NOTES,
        "faq": [
            ("Can I download a Twitter video without X Premium?", "Yes. Public posts need no X account or subscription. X’s own <strong>Download video</strong> is for subscribers."),
            ("Which X links work?", "A post’s own address: x.com/name/status/… or twitter.com/name/status/…, mobile links too. Not profiles or t.co links: open the post first."),
            ("Can I save a video from a protected account?", "Only if your account can see it. It asks, then uses your sign-in from Chrome, Edge, Firefox, Brave, Vivaldi or Opera, not Safari."),
            ("What quality is the video?", "The highest X offers, H.264 where there’s a choice, not re-encoded."),
            ("What if a post has several videos?", "It saves the first one."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["download-instagram-videos-on-mac", "download-tiktok-videos-on-mac", "download-videos-from-links-on-mac"],
    },
    {
        "slug": "download-threads-videos-on-mac", "group": "Saving videos from links",
        "title": "Download Threads videos on Mac (MP4, MP3) – YummyOrange",
        "desc": "Save a Threads video on your Mac: drag its address out of the browser, press Shift, let go on MP4 or MP3. No Threads account needed. Free and open source.",
        "h1": "Save Threads videos on a Mac",
        "short": "Threads videos as MP4, or their sound as MP3.",
        "tile": "Save Threads videos",
        "updated": "2026-12-05",
        "figure_alt": "A Threads post’s address dragged out of the browser’s address bar, the link wheel open with the pointer on MP4, and MP3, M4A and WAV around it.",
        "lede": "To download a Threads video on a Mac, drag the post’s address out of your browser, press <strong>⇧ Shift</strong>, let go on <strong>MP4</strong>. Public posts need no Threads account.",
        "how": "download a Threads video",
        "steps": [
            "Open the post on threads.com. threads.net links work too.",
            "Drag the address out of the address bar.",
            "Press <strong>⇧ Shift</strong> and let go on <strong>MP4</strong>, or <strong>MP3</strong> for sound.",
            "It lands in Downloads, named after the post’s first line.",
        ],
        "meme": [("Me", "Is it threads.net or threads.com now?"), ("Threads", "Yes."), ("YummyOrange", "Both work. Drag either one.")],
        "ways_title": "Three ways to save it",
        "ways": [
            ("Screen recording", f"Built in: <strong>⇧⌘5</strong>, play the post. Any video, but real time; sound only via a mic. <a href=\"{APPLE_SCREEN_RECORDING_GUIDE}\">Apple’s guide</a>."),
            ("YummyOrange", "Drag, press <strong>⇧ Shift</strong>, let go on <strong>MP4</strong>. The largest version Threads offers, not re-encoded. Public posts only."),
            ("Downloader websites", "Paste the link into one. Nothing to install, but usually ads, and a stranger’s site fetches the video."),
        ],
        "more_title": "Good to know",
        "more": [
            "Needs nothing extra. Opens the post signed out, keeps nothing.",
        ] + LINK_NOTES[2:],
        "faq": [
            ("Do I need a Threads account?", "No. It opens the post signed out, as any visitor sees it. Posts that aren’t public won’t download."),
            ("Why does it say the post has no video?", "A signed-out visitor sees no video there: the post is only photos or text, or isn’t public."),
            ("What if a post has several videos?", "It saves the first one."),
            ("Can I save only the sound?", "Yes. Let go on MP3, M4A or WAV."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["download-instagram-videos-on-mac", "download-tiktok-videos-on-mac", "download-videos-from-links-on-mac"],
    },
    {
        "slug": "best-free-file-converter-for-mac", "group": "Comparisons",
        "title": "Best free file converters for Mac, compared – YummyOrange",
        "desc": "Free ways to convert files on a Mac: Finder and Preview for photos, HandBrake for video, YummyOrange for most kinds. What each converts, and its limits.",
        "h1": "The best free file converters for Mac",
        "short": "Built-in tools, HandBrake, VLC, YummyOrange and more, compared.",
        "tile": "Best free converters",
        "updated": "2026-12-05",
        "figure_alt": "The Convert wheel open under a dragged spreadsheet, the pointer on PDF, with ODS, CSV and TSV around it.",
        "lede": "For photos, the best free converter is built in: Finder’s <strong>Convert Image</strong> or Preview’s <strong>Export</strong>. For video, HandBrake. For most kinds of file in one drag, YummyOrange.",
        "how": "convert a file for free",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Drag one file or several, and press <strong>⇧ Shift</strong>.",
            "Let go on a format. A new file appears beside the original.",
        ],
        "meme": [("Me", "What converts this file on a Mac?"), ("Mac", "Depends. Is it a photo?"), ("YummyOrange", "Photo, video or PDF. Drag, ⇧ Shift.")],
        "ways_title": "The free converters, in December 2026",
        "ways": [
            ("Finder and Preview", f"Built in. Control-click › <strong>Quick Actions</strong> › <strong>Convert Image</strong>, or Preview’s <strong>File › Export</strong>. Pictures only; enough for most photo jobs. <a href=\"{APPLE_CONVERT_IMAGE}\">Apple’s guide</a>."),
            ("HandBrake", f"Video with device presets and a queue; makes MP4, MKV and WebM. Free and open source, macOS 10.13 or later. <a href=\"{HANDBRAKE_FEATURES}\">HandBrake’s features</a>."),
            ("VLC", f"A free, open-source player that also converts a video with a profile. Handy if it’s already on your Mac. <a href=\"{VLC_CONVERT}\">VLC’s guide</a>."),
            ("Shutter Encoder", f"Video, audio and images: convert, cut, subtitle, built on FFmpeg. For editors who want every setting. Free, no limits or ads, <a href=\"{SHUTTER_ENCODER}\">its site</a> says."),
            ("YummyOrange", "Drag files, press <strong>⇧ Shift</strong>, let go on a format. Images, video, audio, PDFs, documents and more, many at once. No presets. Free, open source."),
        ],
        "more_title": "What YummyOrange converts",
        "more": [
            "PDFs to <a href=\"pdf-to-word-on-mac\">DOCX</a>, EPUB, XLSX and more; documents to PDF.",
            "Video: MP4, MOV, MKV, WebM, AVI, WMV or GIF.",
            "Sound: MP3, M4A, WAV, FLAC, OGG, Opus, AIFF or WMA.",
            "Images, RAW too, to JPG, PNG, HEIC, WebP and more.",
        ],
        "faq": [
            ("Does a Mac have a built-in file converter?", f"Yes, for common jobs: Finder’s Convert Image and <a href=\"{APPLE_PREVIEW_CONVERT}\">Preview’s Export</a> for pictures, <a href=\"{APPLE_ENCODE_FINDER}\">Encode Selected Video Files</a> for video, and Shortcuts for repeat jobs."),
            ("What’s the best free video converter for Mac?", "HandBrake if you convert video often, for its presets. Finder’s Encode Selected Video Files for one quick copy. YummyOrange for a drag, no settings."),
            ("Do free converters upload my files?", "Online ones do: your file goes to their server. Every app on this page converts on your Mac."),
            ("Which free converters are open source?", f"HandBrake, VLC, YummyOrange, <a href=\"{OPENSHELF}\">OpenShelf</a> and <a href=\"{FILEE}\">Filee</a>, their own sites say. The last three convert with a drag and a key."),
            ("Is YummyOrange free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["convert-files-on-mac", "heic-to-jpg-on-mac", "permute-alternative"],
    },
    {
        # A claude-blog article only (blog/best-free-photo-editor-for-mac), added from the keyword map (7 Dec 2026). A pick-an-app page; YummyOrange is a side box, not ranked.
        "slug": "best-free-photo-editor-for-mac", "group": "Comparisons",
        "title": "Best Free Photo Editor for Mac: Photos, GIMP and 4 More",
        "desc": "The best free photo editor for Mac is Photos, already built in. For layers, GIMP or Affinity; for RAW, darktable. Prices, limits and catches compared.",
        "h1": "The best free photo editors for Mac",
        "tile": "Best free photo editors",
        "updated": "2026-12-07",
        "related": ["resize-images-on-mac", "remove-background-from-image-on-mac", "make-photo-collage-on-mac"],
    },
    {
        # A claude-blog article only (blog/best-free-video-editor-for-mac), added from the keyword map (7 Dec 2026). A pick-an-app page; YummyOrange is a side box, not ranked.
        "slug": "best-free-video-editor-for-mac", "group": "Comparisons",
        "title": "Best free video editors for Mac, compared",
        "desc": "The best free video editors for Mac: iMovie for most people, DaVinci Resolve for pro work, CapCut for social clips, plus Shotcut and Kdenlive, compared.",
        "h1": "The best free video editors for Mac",
        "tile": "Best free video editors",
        "updated": "2026-12-07",
        "related": ["trim-video-on-mac", "split-video-into-parts-on-mac", "crop-video-on-mac"],
    },
    {
        "slug": "tangerine-alternative", "group": "Comparisons",
        "title": "Tangerine file converter alternatives for Mac – YummyOrange",
        "desc": "Free Mac apps that convert files with a drag and a key, like Tangerine: YummyOrange, OpenShelf and Filee, plus Permute and Finder. Prices in December 2026.",
        "h1": "Alternatives to Tangerine for Mac",
        "short": "Free drag-and-key converters, side by side with Tangerine.",
        "tile": "Tangerine alternatives",
        "updated": "2026-12-05",
        "figure_alt": "The Convert wheel open under a dragged photo, the pointer on WebP, with JPG, HEIC, TIFF, AVIF, GIF, BMP, PDF and PPTX around it.",
        "lede": "YummyOrange, OpenShelf and Filee convert files like Leap Studio’s Tangerine, with a drag and a key, for free. Tangerine is free for 20 files, then $14.99 once, in December 2026.",
        "how": "convert a file with a drag and a key",
        "steps": [
            "Open YummyOrange. It lives in the menu bar.",
            "Drag files and press <strong>⇧ Shift</strong>. The Convert wheel opens.",
            "Let go on a format. The original stays as it was.",
            "<strong>⌘ Command</strong> for tools; <strong>⌥ Option</strong> or <strong>⌃ Control</strong> for actions.",
        ],
        "meme": [("Me", "New converter. Same old fingers."), ("Muscle memory", "Shift converts. Control does actions."), ("YummyOrange", "Same here. Control opens Actions too.")],
        "ways_title": "Tangerine and the alternatives, in December 2026",
        "ways": [
            ("Finder", f"Built in. Control-click › <strong>Quick Actions</strong> › <strong>Convert Image</strong>, or <strong>Encode Selected Video Files</strong>. Enough for photos and the odd video. <a href=\"{APPLE_CONVERT_IMAGE}\">Apple’s guide</a>."),
            ("Tangerine", f"Drag, tap <strong>⇧ Shift</strong>, pick a format. Images, video, audio, PDFs, documents and more. First 20 files free, then <a href=\"{TANGERINE_APP_STORE}\">$14.99 once</a> in December 2026."),
            ("YummyOrange", "The same gesture: drag, <strong>⇧ Shift</strong> for formats, <strong>⌘ Command</strong> for tools. Saves videos from links, edits PDF text. Free, open source, no file limit."),
            ("OpenShelf", f"Drag, tap <strong>⇧ Shift</strong>. Some formats need ffmpeg or LibreOffice. Free and open source (MIT). macOS 14 or later, Intel too. <a href=\"{OPENSHELF}\">OpenShelf on GitHub</a>."),
            ("Filee", f"Hold <strong>⌥ Option</strong>, drag, drop on a format. Also Windows and Linux. Free, open source (MIT). Mac: a preview, not yet notarized. <a href=\"{FILEE}\">Filee’s site</a>."),
        ],
        "more_title": "What else YummyOrange does",
        "more": [
            "<strong>Compress</strong> or <strong>Compress to…</strong> a size in MB.",
            "<strong>Trim…</strong>, <strong>Split…</strong>, <strong>Merge</strong>, <strong>Crop…</strong> and <strong>Speed…</strong>.",
            "<strong>Bleep…</strong> and <strong>Redact…</strong> for video and sound.",
            "<strong>Strip Metadata</strong>: a copy without hidden details.",
        ],
        "faq": [
            ("Is Tangerine free?", f"For your first 20 files. Then, in December 2026, a one-time $14.99 Full Unlock on <a href=\"{TANGERINE_APP_STORE}\">the Mac App Store</a>. No subscription."),
            ("Does Tangerine run on Intel Macs?", "No. Its App Store page asks for an Apple M1 chip or later. YummyOrange needs Apple silicon too. OpenShelf and Filee also run on Intel."),
            ("What about Permute?", f"Not a wheel: drag files into its window and pick a preset. <a href=\"{PERMUTE}\">$14.99 once</a> in December 2026, with a free trial. See <a href=\"permute-alternative\">Permute alternatives</a>."),
            ("Are my files uploaded?", "Not by YummyOrange: it converts on your Mac, with no account. Tangerine, OpenShelf and Filee say the same of theirs."),
            ("Is YummyOrange free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["permute-alternative", "best-free-file-converter-for-mac", "convert-files-on-mac"],
    },
    {
        # A claude-blog article only (blog/tangerine-vs-yummyorange): this entry puts it on the hub, the sitemap and llms.txt.
        "slug": "tangerine-vs-yummyorange", "group": "Comparisons",
        "title": "Tangerine vs YummyOrange: Mac file converters compared",
        "desc": "Tangerine and YummyOrange side by side: price, formats, tools, keys and Macs supported, as of December 2026.",
        "h1": "Tangerine vs YummyOrange",
        "tile": "Tangerine vs YummyOrange",
        "updated": "2026-12-06",
        "related": ["tangerine-alternative", "best-free-file-converter-for-mac", "convert-files-on-mac"],
    },
    {
        "slug": "permute-alternative", "group": "Comparisons",
        "title": "Free Permute alternatives for Mac – YummyOrange",
        "desc": "Free alternatives to Permute on a Mac: HandBrake, Shutter Encoder, VLC, YummyOrange and Finder’s video encoder. What each does, its price and macOS needs.",
        "h1": "Free alternatives to Permute on a Mac",
        "short": "HandBrake, Shutter Encoder, VLC, YummyOrange and Finder, compared.",
        "tile": "Permute alternatives",
        "updated": "2026-12-05",
        "figure_alt": "The Convert wheel open under a dragged video, the pointer on GIF, with MOV, MKV, WebM, AVI, WMV, MP3, M4A and WMA around it.",
        "lede": "Free alternatives to Permute: HandBrake for video presets, Shutter Encoder for many functions, YummyOrange for a drag and a key. Permute costs $14.99 once, in December 2026.",
        "how": "convert a video for free",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Drag the videos from Finder and press <strong>⇧ Shift</strong>.",
            "Let go on <strong>MP4</strong>, <strong>WebM</strong>, <strong>GIF</strong> or <strong>MP3</strong>.",
            "Each video gets its own copy next to it.",
            "Smaller file? <strong>⌘ Command</strong>, then <strong>Compress to…</strong> a size in MB.",
        ],
        "meme": [("Me", "I just want an MP4."), ("Video settings", "Codec? Bitrate? Container? Preset?"), ("YummyOrange", "Let go on MP4. That’s it.")],
        "ways_title": "Permute and the free alternatives, in December 2026",
        "ways": [
            ("Finder", f"Built in. Control-click › <strong>Encode Selected Video Files</strong>. For a quick lower-resolution or more compatible copy, or just the sound. <a href=\"{APPLE_ENCODE_FINDER}\">Apple’s tips</a>."),
            ("Permute", f"Drag files into its window, pick a preset. Video, audio, images in 100+ formats; trims, merges, adds subtitles, transcribes. <a href=\"{PERMUTE}\">$14.99 once</a> in December 2026."),
            ("HandBrake", f"Pick a device preset, queue several videos, start. MP4, MKV, WebM; H.264, H.265, AV1. Free and open source, macOS 10.13 or later. <a href=\"{HANDBRAKE_FEATURES}\">HandBrake’s features</a>."),
            ("Shutter Encoder", f"Built on FFmpeg: convert, cut, subtitle video, audio and images. Free, no limits or ads, <a href=\"{SHUTTER_ENCODER}\">its site</a> says. macOS 11.3 or later."),
            ("YummyOrange", "No window: drag, press <strong>⇧ Shift</strong>, let go on a format. MP4, MOV, MKV are H.264 via the Mac’s encoder. No presets. Free, open source."),
        ],
        "more_title": "More YummyOrange does with video and sound",
        "more": [
            "<strong>Trim…</strong>, <strong>Split…</strong>, <strong>Merge</strong>, <strong>Crop…</strong>, <strong>Speed…</strong> (0.25× to 4×).",
            "<strong>Bleep…</strong> words, <strong>Redact…</strong> part of the picture.",
            "<strong>Mute</strong>, or <strong>Normalize</strong> the loudness.",
            "Sound: MP3, M4A, WAV, FLAC, OGG, Opus, AIFF or WMA.",
        ],
        "faq": [
            ("Is Permute free?", f"No. In December 2026 <a href=\"{PERMUTE}\">Permute</a> costs $14.99 once, before tax, after a free trial. It’s also in <a href=\"{SETAPP_PRICING}\">Setapp</a>, a subscription."),
            ("Does Permute 4 work on macOS Sequoia or Sonoma?", "No. In December 2026 it needs macOS 26 on Apple silicon. Buying direct adds a Permute 3 licence, for macOS 11 to 15."),
            ("What’s the best free alternative to Permute?", f"HandBrake for presets and a queue. Shutter Encoder for many options. YummyOrange straight from Finder. <a href=\"{VLC_CONVERT}\">VLC</a> if it’s already on your Mac."),
            ("Does YummyOrange have presets like Permute?", "No. Each petal makes one kind of file: an MP4 is H.264 with AAC sound. To aim for a size, use <strong>Compress to…</strong>."),
            ("Is YummyOrange free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["tangerine-alternative", "best-free-file-converter-for-mac", "mov-to-mp4-on-mac"],
    },
    {
        "slug": "jpg-to-pdf-on-mac", "group": "PDF",
        "title": "JPG to PDF on Mac: combine images into one PDF – YummyOrange",
        "desc": "Combine several JPG, PNG or HEIC pictures into one PDF on a Mac, a page each: in one drag, or with Finder’s Create PDF or Preview. Free, offline.",
        "h1": "Combine images into one PDF on a Mac",
        "short": "Several photos or scans in one PDF, a page each.",
        "tile": "JPG to PDF",
        "updated": "2026-12-05",
        "figure_alt": "The Convert wheel open under a dragged JPG photo, the pointer on PDF.",
        "lede": "To combine JPGs into one PDF on a Mac, select them, drag, press <strong>⌘ Command</strong> and let go on <strong>Make PDF</strong>. Each picture becomes a page.",
        "how": "combine images into one PDF",
        "steps": [
            "Select the pictures in Finder: JPG, PNG, HEIC or a mix.",
            "Start dragging them and press <strong>⌘ Command</strong>.",
            "Let go on <strong>Make PDF</strong>. It shows for two or more pictures.",
            "“name combined.pdf” appears beside the first picture.",
        ],
        "meme": [("Upload form", "One PDF only, please."), ("Me", "I have five phone photos of it."), ("YummyOrange", "Make PDF. Five photos, one PDF.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Finder", f"Built in. Control-click the pictures › <strong>Quick Actions</strong> › <strong>Create PDF</strong>. Pages follow your selection order. <a href=\"{APPLE_FINDER_CREATE_PDF}\">Apple’s guide</a>."),
            ("Preview", f"Built in. Open them in one Preview window, then <strong>File › Print</strong> › <strong>PDF</strong> › <a href=\"{APPLE_SAVE_AS_PDF}\">Save as PDF</a>."),
            ("Adobe Acrobat online", f"Upload the pictures to <a href=\"{ADOBE_JPG_TO_PDF}\">Adobe’s JPG to PDF page</a>. Limited free use (Dec 2026); sign in to download."),
        ],
        "more_title": "More with pictures and PDFs",
        "more": [
            "<strong>Merge PDF</strong> joins PDFs and pictures into one PDF.",
            "<strong>Organize…</strong> reorders, rotates or deletes its pages afterwards.",
            "<a href=\"compress-pdf-to-1mb-on-mac\">Compress to…</a> a size in MB for email.",
            "<strong>⇧ Shift</strong> › <strong>PDF</strong> makes one PDF per picture instead.",
        ],
        "faq": [
            ("What size are the pages?", "A4 or US Letter, following your Mac’s region. A wide picture gets a sideways page."),
            ("Can I change the page order?", "Yes. Drag the new PDF, press <strong>⌘ Command</strong>, let go on <strong>Organize…</strong>, drag pages into place and save."),
            ("Does it work with HEIC photos or scans?", "Yes, with JPG, PNG, HEIC and other pictures. Each page of a multi-page TIFF scan becomes its own page."),
            ("Can I add a PDF to the pictures?", "Yes. Drag it along with the pictures and let go on <strong>Merge PDF</strong> instead."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["pdf-to-jpg-on-mac", "compress-pdf-to-1mb-on-mac", "heic-to-jpg-on-mac"],
    },
    {
        "slug": "password-protect-pdf-on-mac", "group": "PDF",
        "title": "Password-protect a PDF on Mac for free – YummyOrange",
        "desc": "Add a password to a PDF on a Mac in one drag, or with Preview or the Print dialog, and remove a password you know. Free, nothing uploaded.",
        "h1": "Password-protect a PDF on a Mac",
        "short": "A copy of a PDF that needs a password to open.",
        "tile": "Lock a PDF",
        "updated": "2026-12-05",
        "figure_alt": "The Tools wheel open under a dragged PDF, the pointer on Add Password, with the other PDF tools around it.",
        "lede": "To password-protect a PDF on a Mac, drag it, press <strong>⌘ Command</strong>, let go on <strong>Add Password</strong> and type a password. A locked copy is saved beside it.",
        "how": "password-protect a PDF",
        "steps": [
            "Start dragging the PDF and press <strong>⌘ Command</strong>.",
            "Let go on <strong>Add Password</strong>.",
            "Type the password twice and click <strong>Protect</strong>.",
            "“name protected.pdf” appears beside it. The original stays as it was.",
        ],
        "meme": [("Me", "Lock this PDF before I email it."), ("YummyOrange", "Add Password. “tax protected.pdf” saved."), ("Me", "What if I forget the password?"), ("YummyOrange", "Then I can’t open it either.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Preview", f"Built in. <strong>File › Export</strong> › <strong>Permissions</strong>: a password to open, plus <a href=\"{APPLE_PREVIEW_PASSWORD}\">printing and copying limits</a>."),
            ("Print dialog", f"Built in, in apps that print: <strong>File › Print</strong> › <strong>PDF</strong> › <strong>Save as PDF</strong> › <a href=\"{APPLE_SAVE_AS_PDF}\">Security Options</a>."),
            ("Adobe Acrobat online", f"Upload the PDF to <a href=\"{ADOBE_PROTECT_PDF}\">Adobe’s protect PDF page</a> and set a password. Free (Dec 2026)."),
        ],
        "faq": [
            ("How do I remove a PDF password?", "Drag the locked PDF and press <strong>⌘ Command</strong>: <strong>Add Password</strong> becomes <strong>Remove Password</strong>. Let go on it and type the password."),
            ("Can it remove a password I don’t know?", "No. <strong>Remove Password</strong> needs the PDF’s password. It doesn’t guess or crack it."),
            ("Can I lock several PDFs at once?", "Yes. Drag them together. Each gets its own protected copy, all with the same password."),
            ("Can I block printing or copying?", "Not with Add Password: the one password opens the PDF fully. Preview’s <strong>Permissions</strong> can limit printing and copying."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["edit-pdf-on-mac", "compress-pdf-to-1mb-on-mac", "remove-metadata-on-mac"],
    },
    {
        # A claude-blog article only (blog/sign-pdf-on-mac), added from the keyword map (7 Dec 2026). Its tile still was drawn by the release app's --snapshot.
        "slug": "sign-pdf-on-mac", "group": "PDF",
        "title": "Sign a PDF on Mac: draw your signature once, reuse it",
        "desc": "Sign a PDF on a Mac with Preview, Quick Look or Mail, or one drag in a free app. Draw your signature once, reuse it, type names and dates.",
        "h1": "Sign a PDF on a Mac",
        "tile": "Sign PDF",
        "updated": "2026-12-07",
        "related": ["edit-pdf-on-mac", "password-protect-pdf-on-mac", "merge-pdf-on-mac"],
    },
    {
        # A claude-blog article only (blog/remove-background-from-image-on-mac), added from the keyword map (6 Dec 2026).
        # Its still is the app's own Add Background window with the photo's own background removed.
        "slug": "remove-background-from-image-on-mac", "group": "Images",
        "title": "Background remover for Mac: remove a photo's background free",
        "desc": "Remove the background from an image on a Mac for free: Finder, Preview, Photos or one drag in a free app. Transparent PNG or a new background.",
        "h1": "Remove the background from an image on a Mac",
        "tile": "Remove background",
        "updated": "2026-12-06",
        "related": ["resize-images-on-mac", "make-photo-collage-on-mac", "heic-to-jpg-on-mac"],
    },
    {
        "slug": "resize-images-on-mac", "group": "Images",
        "title": "Resize images on Mac, one or a whole batch – YummyOrange",
        "desc": "Resize photos on a Mac by percentage, width, height or long edge, one or a whole batch, in one drag or with Preview. The originals stay as they are.",
        "h1": "Resize images on a Mac",
        "short": "Smaller copies by %, width, height or long edge, many at once.",
        "tile": "Resize images",
        "updated": "2026-12-05",
        "figure_alt": "The Tools wheel open under a dragged photo, the pointer on Resize…, with the other image tools around it.",
        "lede": "To resize images on a Mac, drag them, press <strong>⌘ Command</strong> and let go on <strong>Resize…</strong>. Choose a percentage or pixel size; each gets a resized copy.",
        "how": "resize images",
        "steps": [
            "Select one picture or many, and start dragging.",
            "Press <strong>⌘ Command</strong> and let go on <strong>Resize…</strong>.",
            "In <strong>Resize by</strong>, choose Percentage, Width, Height or Long edge.",
            "Type the <strong>Size</strong> and click <strong>Resize</strong>.",
            "“name resized” copies appear beside them, in the same format.",
        ],
        "meme": [("Upload form", "Photos up to 1920 pixels wide."), ("Me", "Mine are 6000. All thirty."), ("YummyOrange", "Resize… Width 1920. Thirty copies.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Preview", f"Built in. Open them in one window, select them in the sidebar, <strong>Tools</strong> › <a href=\"{APPLE_PREVIEW_RESIZE}\">Adjust Size</a>."),
            ("Finder", f"Built in. Control-click › <strong>Quick Actions</strong>, then <a href=\"{APPLE_CONVERT_IMAGE}\">Convert Image</a>: choose a format and a size."),
            ("Photos", f"Built in, for photos in your library: <strong>File › Export › Export Photos</strong>, then set <a href=\"{APPLE_PHOTOS_EXPORT}\">Size</a>."),
        ],
        "more_title": "More for pictures",
        "more": [
            "<strong>Half Size</strong> halves width and height in one go.",
            "<strong>Compress to…</strong> aims at a size in MB instead.",
            "<strong>Crop…</strong> trims the edges; <strong>Add Frame…</strong> adds a border.",
            "<a href=\"make-photo-collage-on-mac\">Collage…</a> puts several pictures in one grid.",
        ],
        "faq": [
            ("Can it make a picture bigger?", "Only with <strong>Allow enlarging</strong> ticked; it’s off at first. SVG drawings are redrawn sharp at any size, as PNG."),
            ("Does it keep the proportions?", "Yes. You set one side, or a percentage, and the other side follows."),
            ("Is the location kept?", "Yes: date, camera details and location stay. <strong>Strip Metadata</strong>, on the same wheel, saves a copy without them."),
            ("Do animated GIFs still move?", "Yes. Every frame of an animated GIF or PNG is resized."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["heic-to-jpg-on-mac", "compress-files-on-mac", "make-photo-collage-on-mac"],
    },
    {
        # A claude-blog article only (blog/crop-image-on-mac), added from the keyword map (7 Dec 2026). Its tile still was drawn by the release app's --snapshot.
        "slug": "crop-image-on-mac", "group": "Images",
        "title": "Crop an Image on Mac: 4 Free Ways (1:1, 4:5, 9:16)",
        "desc": "Crop an image on a Mac for free in Preview: select the part to keep and click Crop. Plus Quick Look, Photos, and exact 1:1, 4:5 or 9:16 crops.",
        "h1": "Crop an image on a Mac",
        "tile": "Crop images",
        "updated": "2026-12-07",
        "related": ["resize-images-on-mac", "crop-video-on-mac", "remove-metadata-on-mac"],
    },
    {
        "slug": "make-photo-collage-on-mac", "group": "Images",
        "title": "Make a photo collage on Mac for free – YummyOrange",
        "desc": "Put several photos into one grid picture on a Mac in one drag: set the columns, width, spacing and background colour. Or use Keynote or Freeform.",
        "h1": "Make a photo collage on a Mac",
        "short": "Several photos in one grid picture, with spacing and a background.",
        "tile": "Photo collage",
        "updated": "2026-12-05",
        "figure_alt": "A collage of six landscape pictures in three columns with white spacing, made by Collage… and saved as “lake collage.jpg”.",
        "lede": "To make a photo collage on a Mac, select the photos, drag, press <strong>⌘ Command</strong> and let go on <strong>Collage…</strong>. You get one grid picture, “name collage.jpg”.",
        "how": "make a photo collage",
        "steps": [
            "Select two or more photos and start dragging.",
            "Press <strong>⌘ Command</strong> and let go on <strong>Collage…</strong>.",
            "Set <strong>Columns</strong> (0 picks for you), <strong>Width</strong>, <strong>Spacing</strong>, <strong>Background</strong>.",
            "Choose <strong>Fill cells</strong> or <strong>Fit inside cells</strong>; click <strong>Make Collage</strong>.",
            "“name collage.jpg” appears beside the first photo.",
        ],
        "meme": [("Me", "Six photos, one picture, please."), ("Keynote", "New slide. Drag. Arrange. Export."), ("YummyOrange", "Collage… One grid. “beach collage.jpg”.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Keynote", f"Apple’s app, free (Dec 2026). Drag photos onto a slide, then <a href=\"{KEYNOTE_EXPORT}\">File › Export To › Images</a>."),
            ("Freeform", f"Drag photos onto a board, then <a href=\"{FREEFORM_EXPORT}\">File › Export Board as PDF</a>: a PDF, not a picture."),
            ("Adobe Express", f"In a browser: <a href=\"{ADOBE_EXPRESS_COLLAGE}\">collage templates</a>, free (Dec 2026). You upload the photos."),
        ],
        "more_title": "More with several photos",
        "more": [
            "<a href=\"jpg-to-pdf-on-mac\">Make PDF</a> puts each photo on its own page.",
            "<strong>Add Frame…</strong> gives the collage a border or round corners.",
            "<a href=\"resize-images-on-mac\">Resize…</a> or <strong>Compress to…</strong> it for an upload.",
        ],
        "faq": [
            ("How are the photos laid out?", "In a grid of equal cells, in the order you dragged them. A short last row is centred."),
            ("What does Columns 0 do?", "It picks the columns for you, aiming at a landscape 4:3 sheet with few empty cells."),
            ("Fill or fit?", "<strong>Fill cells</strong> crops each photo’s edges to fill its cell. <strong>Fit inside cells</strong> shows whole photos, with background around them."),
            ("How big is the collage?", "2400 pixels wide unless you change it (100 to 20,000). The height follows the grid. JPG, or PNG if anything is see-through."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["resize-images-on-mac", "jpg-to-pdf-on-mac", "read-qr-code-from-image-on-mac"],
    },
    {
        # A claude-blog article only (blog/transfer-photos-from-iphone-to-mac), added from the keyword map (7 Dec 2026). Its tile still was drawn by the release app's --snapshot.
        "slug": "transfer-photos-from-iphone-to-mac", "group": "Images",
        "title": "Transfer photos from iPhone to Mac: 5 free ways",
        "desc": "Move photos from an iPhone to a Mac for free: AirDrop for a few, Photos or Image Capture with a cable for many, iCloud Photos for all. Steps and fixes.",
        "h1": "Transfer photos from an iPhone to a Mac",
        "tile": "iPhone photos to Mac",
        "updated": "2026-12-07",
        "related": ["heic-to-jpg-on-mac", "remove-metadata-on-mac", "resize-images-on-mac"],
    },
    {
        "slug": "video-to-gif-on-mac", "group": "Video and audio",
        "title": "Convert video to GIF on Mac for free – YummyOrange",
        "desc": "Turn a video into a looping GIF on a Mac: drag it, press Shift, let go on GIF. What the GIF gets, and the other ways: Photos, Shortcuts, Gifski.",
        "h1": "Convert a video to a GIF on a Mac",
        "short": "Any video to a looping GIF, up to 720 pixels wide.",
        "tile": "Video to GIF",
        "updated": "2026-12-05",
        "lede": "To turn a video into a GIF on a Mac, drag it, press <strong>⇧ Shift</strong> and let go on <strong>GIF</strong>. A looping GIF is saved next to it.",
        "figure_alt": "The Convert wheel open under a dragged video, the pointer on GIF, with MOV, MKV, WebM, AVI, WMV, MP3, M4A and WMA around it.",
        "how": "convert a video to a GIF",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Start dragging the video and press <strong>⇧ Shift</strong>.",
            "Let go on <strong>GIF</strong>. “name.gif” appears beside the video.",
        ],
        "meme": [("Me", "QuickTime, save this clip as a GIF?"), ("QuickTime", "4K, 1080p, 720p or 480p?"),
                 ("YummyOrange", "Shift, GIF. It loops forever.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Photos", f"Built in, Live Photos only: <strong>Bounce</strong>, then <strong>File › Export › Export GIF</strong>. <a href=\"{PHOTOS_LIVE_GIF}\">Apple’s guide</a>."),
            ("Shortcuts", f"Built in. The <strong>Make GIF</strong> action, in a shortcut you build; <a href=\"{SHORTCUTS_INTRO}\">Apple’s example</a> uses photos."),
            ("QuickTime Player", f"Built in, but <a href=\"{APPLE_QT_EXPORT}\">Export As</a> offers 4K, 1080p, 720p, 480p and Audio Only. No GIF."),
            ("Gifski", f"Made for video to GIF. Free on the <a href=\"{GIFSKI}\">Mac App Store</a> in December 2026; needs macOS 26."),
        ],
        "more_title": "What the GIF gets",
        "more": [
            "12 frames a second, at most 720 pixels wide.",
            "A palette of colours made for each clip.",
            "No sound. It loops forever.",
            "Several videos at once, one GIF each.",
        ],
        "faq": [
            ("How long can the GIF be?", "YummyOrange sets no limit. For a short GIF, <strong>Trim…</strong> the video first (drag, <strong>⌘ Command</strong>), then convert the trimmed copy."),
            ("How do I make the GIF smaller?", "Convert less: <strong>Trim…</strong> shortens the video and <strong>Crop…</strong> cuts the picture down. Then convert that copy."),
            ("Does it work with screen recordings and iPhone videos?", "Yes. <strong>GIF</strong> is on the Convert wheel for every video: MOV, MP4, MKV, WebM and more."),
            ("Is the video changed?", "No. The GIF is a new file beside it; if “name.gif” is taken, it’s “name 2.gif”."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["trim-video-on-mac", "mov-to-mp4-on-mac", "crop-video-on-mac"],
    },
    {
        "slug": "webp-to-jpg-on-mac", "group": "Converting",
        "title": "Convert WebP to JPG on Mac for free – YummyOrange",
        "desc": "Turn WebP images from the web into JPG on a Mac: drag, press Shift, let go on JPG. Or use Preview or Finder. What happens to transparency and animation.",
        "h1": "Convert WebP to JPG on a Mac",
        "short": "WebP images to JPG, PNG or PDF, many at once.",
        "tile": "WebP to JPG",
        "updated": "2026-12-05",
        "lede": "To convert WebP to JPG on a Mac, drag the images, press <strong>⇧ Shift</strong> and let go on <strong>JPG</strong>. Each gets a JPG copy beside it.",
        "figure_alt": "The Convert wheel open under a dragged WebP image, the pointer on JPG, with PNG, HEIC, TIFF, AVIF, GIF, BMP, PDF and PPTX around it.",
        "how": "convert WebP to JPG",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Select the WebP images, start dragging, press <strong>⇧ Shift</strong>.",
            "Let go on <strong>JPG</strong>. “name.jpg” appears beside each one.",
        ],
        "meme": [("Me", "Saved a picture. It’s a .webp."), ("Upload form", "JPG or PNG only."),
                 ("YummyOrange", "Shift, JPG. Upload away.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Preview", f"Built in. Open it, choose <strong>File › Export</strong>, set Format to JPEG and the quality. <a href=\"{APPLE_PREVIEW_CONVERT}\">Apple’s guide</a>."),
            ("Finder", f"Built in. Control-click › <strong>Quick Actions</strong> › <strong>Convert Image</strong>. <a href=\"{APPLE_CONVERT_IMAGE}\">Apple’s guide</a> shows HEIC to JPEG."),
            ("Websites", "Online converters work too, but the image goes to someone else’s server."),
        ],
        "more_title": "What the JPG gets",
        "more": [
            "85% quality, the same size in pixels.",
            "See-through areas turn white.",
            "An animated WebP gives its first frame.",
            "Any camera and location details stay.",
        ],
        "faq": [
            ("What is WebP?", f"Google’s image format for the web. <a href=\"{WEBP_GOOGLE}\">Google says</a> its lossy images are 25–34% smaller than comparable JPEGs."),
            ("How do I keep transparency or animation?", "Choose <strong>PNG</strong> on the same wheel: it keeps see-through areas and every frame. <strong>GIF</strong> keeps the animation too."),
            ("Can I make the JPG smaller?", "Yes. Drag it, press <strong>⌘ Command</strong>, let go on <strong>Compress to…</strong> and type a size in MB."),
            ("Can I turn a JPG into WebP?", "Yes. Drag the JPG, press <strong>⇧ Shift</strong> and let go on <strong>WebP</strong>."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["heic-to-jpg-on-mac", "resize-images-on-mac", "convert-files-on-mac"],
    },
    {
        "slug": "speed-up-video-on-mac", "group": "Video and audio",
        "title": "Speed up a video on Mac for free – YummyOrange",
        "desc": "Speed up or slow down a video on a Mac, from 0.25× to 4×, with voices at their own pitch, saved as a new file. Plus what QuickTime, iMovie and Photos do.",
        "h1": "Speed up a video on a Mac",
        "short": "0.25× to 4×, pitch kept, in the video’s own format.",
        "tile": "Speed up a video",
        "updated": "2026-12-05",
        "lede": "To speed up a video on a Mac, drag it, press <strong>⌘ Command</strong>, let go on <strong>Speed…</strong> and pick up to 4×. <strong>Keep pitch</strong> stops the chipmunk voice.",
        "figure_alt": "The Tools wheel open under a dragged video, the pointer on Speed…, with the other video tools around it.",
        "how": "speed up a video",
        "steps": [
            "Drag the video and press <strong>⌘ Command</strong>.",
            "Let go on <strong>Speed…</strong>.",
            "Choose <strong>1.25×</strong>, <strong>1.5×</strong>, <strong>2×</strong> or <strong>4×</strong>.",
            "Leave <strong>Keep pitch</strong> ticked and click <strong>Change Speed</strong>.",
            "“name 2x.mp4” is saved beside the original.",
        ],
        "meme": [("Me", "QuickTime, save this at 2×?"), ("QuickTime", "I can play it at 2×."),
                 ("YummyOrange", "Speed…, 2×. Saved as a new file.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("QuickTime Player", f"Built in, for watching: Option-click the forward button for 1.1× to 2×. <a href=\"{QT_PLAY}\">Apple’s guide</a>."),
            ("iMovie", f"Select the clip, click the Speed button, choose <strong>Fast</strong>, tick <strong>Preserve Pitch</strong>, export. <a href=\"{IMOVIE_SPEED}\">Apple’s guide</a>."),
            ("Photos", f"Built in, for slowing down videos shot at a high frame rate. <a href=\"{PHOTOS_VIDEO}\">Apple’s guide</a> describes no speed-up."),
            ("ffmpeg in Terminal", f"<code>setpts</code> for the picture, <code>atempo</code> for the sound, as YummyOrange uses. <a href=\"{FFMPEG_ATEMPO}\">ffmpeg’s docs</a>."),
        ],
        "more_title": "Good to know",
        "more": [
            "Sound files too: podcasts, voice memos, lectures.",
            "Several files at once, a new copy each.",
            "It remembers the speed you chose last.",
        ],
        "faq": [
            ("Can I slow a video down?", "Yes. Choose <strong>0.25×</strong>, <strong>0.5×</strong> or <strong>0.75×</strong> in the same window."),
            ("What does Keep pitch do?", "Ticked, voices keep their own pitch, only faster. Unticked, the sound speeds up like a tape and goes higher."),
            ("Does it keep the format and frame rate?", "Yes. An MP4 stays an MP4 and a MOV a MOV, at the video’s own frame rate. The picture is re-encoded."),
            ("Can I speed up only part of a video?", "Yes, in three steps: <strong>Split…</strong> it into parts, speed up the part you want, then <strong>Merge</strong> them back."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["trim-video-on-mac", "split-video-into-parts-on-mac", "video-to-gif-on-mac"],
    },
    {
        "slug": "crop-video-on-mac", "group": "Video and audio",
        "title": "Crop a video on Mac for free – YummyOrange",
        "desc": "Crop a video on a Mac: drag a frame over the picture or pick a shape such as 9:16 or 1:1, then save. The sound is kept. Plus what Photos and iMovie do.",
        "h1": "Crop a video on a Mac",
        "short": "Drag a frame, or pick 1:1, 4:5, 16:9 or 9:16.",
        "tile": "Crop a video",
        "updated": "2026-12-05",
        "lede": "To crop a video on a Mac, drag it, press <strong>⌘ Command</strong> and let go on <strong>Crop…</strong>. Drag the frame or pick a shape, then save.",
        "figure_alt": "The Tools wheel open under a dragged video, the pointer on Crop…, with the other video tools around it.",
        "how": "crop a video",
        "steps": [
            "Drag the video, press <strong>⌘ Command</strong>, let go on <strong>Crop…</strong>.",
            "Drag the frame’s corners or edges; drag inside it to move it.",
            "Or pick a shape in <strong>Aspect Ratio</strong>, such as <strong>9:16</strong>.",
            "Press <strong>Return</strong>. “name cropped.mp4” is saved beside the original.",
        ],
        "meme": [("Me", "QuickTime, crop this to a square?"), ("QuickTime", "Trim, split, rotate, flip. No crop."),
                 ("iMovie", "Crop, yes. At 16:9."), ("YummyOrange", "Crop…, 1:1, Return. Done.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Photos", f"Built in, for videos in your library: <strong>Edit</strong> › <strong>Crop</strong>, drag the rectangle. <a href=\"{PHOTOS_VIDEO}\">Apple’s guide</a>."),
            ("iMovie", f"Click the Cropping button, then <strong>Crop to Fill</strong>. <a href=\"{IMOVIE_CROP}\">Apple says</a> that frame is fixed at 16:9."),
            ("QuickTime Player", f"Built in, but it trims, splits, rotates and flips; <a href=\"{QT_GUIDE}\">Apple’s guide</a> lists no crop."),
            ("ffmpeg in Terminal", f"The <a href=\"{FFMPEG_CROP}\">crop filter</a>, which YummyOrange uses too; you type the size and position in pixels."),
        ],
        "more_title": "Good to know",
        "more": [
            "The size in pixels shows as you drag.",
            "<strong>⌥ Option</strong> and the arrow keys nudge the frame.",
            "<strong>Reset</strong> brings back the whole picture.",
        ],
        "faq": [
            ("Which shapes can I pick?", "<strong>Free</strong>, <strong>Original</strong>, <strong>1:1</strong>, <strong>4:5</strong>, <strong>16:9</strong>, <strong>9:16</strong> and <strong>4:3</strong>. In Free, hold <strong>⇧ Shift</strong> while dragging to keep the shape."),
            ("How do I make a vertical video?", "Choose <strong>9:16</strong>. The frame becomes the largest 9:16 that fits around its centre; drag it into place."),
            ("Does cropping lose quality?", "The picture is re-encoded in the video’s own format, so an MP4 stays an MP4. The sound is copied untouched."),
            ("Can I check other frames?", "Yes. The film strip lets you check the crop on any frame before you save."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["trim-video-on-mac", "blur-part-of-video-on-mac", "speed-up-video-on-mac"],
    },
    {
        "slug": "read-qr-code-from-image-on-mac", "group": "Images",
        "title": "Read a QR code from an image or screenshot on Mac – YummyOrange",
        "desc": "Read a QR code in a screenshot or photo on your Mac: drag the image, press Command, let go on Read QR Code. The text is copied. Free, works offline.",
        "h1": "Read a QR code from an image on a Mac",
        "short": "QR codes and barcodes in screenshots and photos, copied as text.",
        "tile": "Read QR codes",
        "updated": "2026-12-05",
        "lede": "To read a QR code in a screenshot or photo on a Mac, drag it, press <strong>⌘ Command</strong>, let go on <strong>Read QR Code</strong>. Its text is copied.",
        "figure_alt": "The Tools wheel open under a dragged screenshot, the pointer on Read QR Code, with Compress, Resize, Crop, Extract Text and the other image tools around it.",
        "how": "read a QR code from an image",
        "steps": [
            "Take a screenshot of the code, or find the photo.",
            "Drag the image and press <strong>⌘ Command</strong>.",
            "Let go on <strong>Read QR Code</strong>.",
            "Paste the text anywhere. “name codes.txt” keeps a copy.",
        ],
        "meme": [("Me", "There’s a QR code on my screen."), ("My iPhone", "Point me at it, I guess?"), ("YummyOrange", "Drag the screenshot. Link copied.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("iPhone Camera", f"Point it at the code on your screen, tap the link. <a href=\"{QR_IPHONE}\">Apple’s guide</a>."),
            ("Online QR readers", "Upload the image to a website. Nothing to install, but the picture leaves your Mac."),
            ("Screenshot apps", "Some paid capture tools, like CleanShot X and TextSniper, read QR codes on screen."),
            ("YummyOrange", "Drag, <strong>⌘ Command</strong>, <strong>Read QR Code</strong>. Several images at once, offline."),
        ],
        "more_title": "What it reads",
        "more": [
            "QR codes, plus Aztec, Data Matrix and PDF417.",
            "Barcodes on products: EAN, UPC, Code 128.",
            "Several codes in one picture, in reading order.",
            "Screenshots and photos: PNG, JPG, HEIC, WebP.",
        ],
        "faq": [
            ("Can a Mac read a QR code from a screenshot?", "Yes, with YummyOrange: drag the screenshot, press <strong>⌘ Command</strong>, let go on <strong>Read QR Code</strong>. Nothing is uploaded."),
            ("Where does the result go?", "To the clipboard, ready to paste, and to “name codes.txt” beside the image. A note shows the first code."),
            ("Does it open the link?", "No. It only copies it, so you can see where it goes before you open it."),
            ("Can it read a QR code in a PDF?", "Not directly. Convert the page to PNG first (<strong>⇧ Shift</strong> › <strong>PNG</strong>), then read that image."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["copy-text-from-scanned-pdf-on-mac", "resize-images-on-mac", "remove-metadata-on-mac"],
    },
    {
        # A claude-blog article only (blog/image-to-text-on-mac), added from the keyword map (7 Dec 2026). Its tile still was drawn by the release app's --snapshot.
        "slug": "image-to-text-on-mac", "group": "Images",
        "title": "Image to text on Mac: copy text from a photo or screenshot",
        "desc": "Copy text from a photo or screenshot on a Mac with Live Text or a Shortcuts Quick Action, or save each image as a .txt file in one drag. Free, offline.",
        "h1": "Copy text from an image on a Mac",
        "tile": "Image to text",
        "updated": "2026-12-07",
        "related": ["copy-text-from-scanned-pdf-on-mac", "read-qr-code-from-image-on-mac", "jpg-to-pdf-on-mac"],
    },
    {
        "slug": "copy-text-from-scanned-pdf-on-mac", "group": "PDF",
        "title": "Copy text from a scanned PDF on Mac, free OCR – YummyOrange",
        "desc": "Get the text out of a scanned PDF or a photo of a page on your Mac: drag it, press Command, let go on Extract Text. On-device OCR, free, nothing uploaded.",
        "h1": "Copy text from a scanned PDF on a Mac",
        "short": "Scanned PDFs and photos of pages to text you can copy.",
        "tile": "Text from scans",
        "updated": "2026-12-05",
        "lede": "To get text out of a scanned PDF on a Mac, drag it, press <strong>⌘ Command</strong> and let go on <strong>Extract Text</strong>. A .txt with every page appears beside it.",
        "figure_alt": "The Tools wheel open under a dragged PDF, the pointer on Extract Text, with Compress, Split Pages, Add Password and the other PDF tools around it.",
        "how": "copy text from a scanned PDF",
        "steps": [
            "Drag the scanned PDF, or a photo of a page.",
            "Press <strong>⌘ Command</strong> and let go on <strong>Extract Text</strong>.",
            "“name.txt” appears beside it, page after page.",
        ],
        "meme": [("Me", "Copy the text from this scan."), ("The scan", "I’m just a picture of text."), ("YummyOrange", "Extract Text. Every page, as text.")],
        "ways_title": "Other ways to get the text",
        "ways": [
            ("Live Text in Preview", f"Built in. Select text in an image, Control-click, <strong>Copy Text</strong>. <a href=\"{PREVIEW_LIVE_TEXT}\">Apple’s guide</a>."),
            ("Google Docs", f"Upload to Drive, <strong>Open with › Google Docs</strong>. Best for files up to 2 MB, <a href=\"{DRIVE_OCR}\">says Google</a>."),
            ("Paid PDF apps", "PDF Expert, Acrobat and others make scans searchable, usually with a subscription."),
            ("YummyOrange", "Drag, <strong>⌘ Command</strong>, <strong>Extract Text</strong>. On your Mac, every page, several files at once."),
        ],
        "more_title": "Good to know",
        "more": [
            "Pages with real text are copied, not re-read.",
            "Sideways pages are read the right way up.",
            "macOS 15 or later detects the language itself.",
        ],
        "faq": [
            ("Is the OCR done online?", "No. Apple’s Vision text recognition runs on your Mac. Nothing is uploaded, and it works offline."),
            ("Does it make the PDF searchable?", "No. It saves the words to a .txt file beside the PDF; the PDF isn’t changed."),
            ("Does it work on photos and screenshots?", "Yes. Drag a JPG, PNG or HEIC and let go on <strong>Extract Text</strong>. A multi-page TIFF gives every page."),
            ("How accurate is it?", "Sharp, straight scans read best. Check names and numbers before relying on them, as with any OCR."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["pdf-to-word-on-mac", "edit-pdf-on-mac", "read-qr-code-from-image-on-mac"],
    },
    {
        "slug": "epub-to-pdf-on-mac", "group": "Converting",
        "title": "Convert EPUB to PDF on Mac for free – YummyOrange",
        "desc": "Turn an EPUB into a PDF on your Mac: drag it, press Shift, let go on PDF. Keeps the book’s styles, pictures and chapters. Free and offline; how Calibre compares.",
        "h1": "Convert EPUB to PDF on a Mac",
        "short": "Ebooks to PDFs with their styles, pictures and chapters.",
        "tile": "EPUB to PDF",
        "updated": "2026-12-05",
        "lede": "To turn an EPUB into a PDF on a Mac, drag it, press <strong>⇧ Shift</strong> and let go on <strong>PDF</strong>. The book keeps its styles, pictures and chapter bookmarks.",
        "figure_alt": "The Convert wheel open under a dragged EPUB book, the pointer on PDF, with DOCX, TXT, Markdown and HTML around it.",
        "how": "convert an EPUB to PDF",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Drag the .epub and press <strong>⇧ Shift</strong>.",
            "Let go on <strong>PDF</strong>. “name.pdf” appears beside the book.",
        ],
        "meme": [("Me", "Send me that book as a PDF?"), ("Friend", "I only have the EPUB."), ("YummyOrange", "Shift, PDF. Chapters become bookmarks.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Calibre", f"Free and open source. Add the book, <strong>Convert books</strong>, pick PDF. Many settings. <a href=\"{CALIBRE_CONVERT}\">Calibre’s manual</a>."),
            ("Online converters", "Upload the book to a website. No install, but the book leaves your Mac."),
            ("YummyOrange", "Drag, <strong>⇧ Shift</strong>, <strong>PDF</strong>. Keeps the book’s own styles; several books at once."),
        ],
        "more_title": "What the PDF gets",
        "more": [
            "A4 or Letter pages, from your region.",
            "Bookmarks from the book’s table of contents.",
            "The book’s own fonts, pictures and styles.",
            "Real text you can search and copy.",
        ],
        "faq": [
            ("Does it work with Apple Books or Kindle purchases?", "Not with DRM-protected books: it says so and stops. DRM-free EPUBs, like many free and indie books, work."),
            ("Can I pick the page size?", "It uses A4 or Letter, whichever your region uses, with margins that suit printing."),
            ("What else can an EPUB become?", "<strong>DOCX</strong>, <strong>TXT</strong>, <strong>Markdown</strong> or <strong>HTML</strong>, on the same Convert wheel."),
            ("Can I make an EPUB from a PDF or Word file?", "Yes. Drag it, press <strong>⇧ Shift</strong>, let go on <strong>EPUB</strong>. Works for DOCX, Pages, text files and PDFs."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["pages-to-word-on-mac", "pdf-to-word-on-mac", "convert-files-on-mac"],
    },
    {
        "slug": "pages-to-word-on-mac", "group": "Converting",
        "title": "Convert Pages to Word on Mac, even without Pages – YummyOrange",
        "desc": "Turn a .pages file into a Word document on your Mac, with or without the Pages app: drag it, press Shift, let go on DOCX, or PDF. Free, nothing uploaded.",
        "h1": "Convert a Pages file to Word on a Mac",
        "short": "Pages documents to DOCX or PDF, no Pages app needed.",
        "tile": "Pages to Word",
        "updated": "2026-12-05",
        "lede": "To convert a Pages file to Word on a Mac, drag it, press <strong>⇧ Shift</strong> and let go on <strong>DOCX</strong>. You don’t need the Pages app.",
        "figure_alt": "The Convert wheel open under a dragged Pages document, the pointer on DOCX, with PDF, RTF, HTML, TXT, Markdown and EPUB around it.",
        "how": "convert a Pages file to Word",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Drag the .pages file and press <strong>⇧ Shift</strong>.",
            "Let go on <strong>DOCX</strong>, or <strong>PDF</strong>. Saved beside it.",
        ],
        "meme": [("Coworker", "Here’s the doc. It’s a .pages file."), ("Word", "Never heard of her."), ("YummyOrange", "Shift, DOCX. Now Word opens it.")],
        "ways_title": "Other ways",
        "ways": [
            ("Pages", f"Free from Apple. <strong>File › Export To › Word</strong>. Closest layout, if you have it. <a href=\"{PAGES_EXPORT}\">Apple’s guide</a>."),
            ("iCloud.com", f"Pages in a browser converts too; the file goes through iCloud. <a href=\"{IWORK_CONVERT}\">Apple’s guide</a>."),
            ("LibreOffice", f"Free office suite that opens many .pages files. Layout can shift. <a href=\"{LIBREOFFICE}\">libreoffice.org</a>."),
            ("YummyOrange", "Drag, <strong>⇧ Shift</strong>, <strong>DOCX</strong>. No Pages app, no upload. Text, styles and pictures come along."),
        ],
        "more_title": "What comes along",
        "more": [
            "Text with headings, bold, italics and lists.",
            "The pictures in the document.",
            "Text boxes from page-layout documents.",
            "Also: PDF, RTF, TXT, Markdown, HTML, EPUB.",
        ],
        "faq": [
            ("Can I open a Pages file without Pages?", "Yes. Convert it to DOCX or PDF and open that. YummyOrange reads the .pages file itself."),
            ("Will it look exactly the same?", "Close, not identical: text, styles and pictures carry over, complex layouts can shift. Pages itself gives the closest Word file."),
            ("Does it work with old Pages files?", "Yes. Current Pages documents and Pages ’09 ones."),
            ("Can I turn Word into Pages?", "No. YummyOrange reads Pages files but doesn’t write them. Pages opens Word files itself."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["pdf-to-word-on-mac", "epub-to-pdf-on-mac", "convert-files-on-mac"],
    },
    {
        # A claude-blog article only (blog/word-to-pdf-on-mac), added from the keyword map (7 Dec 2026). Its tile still was drawn by the release app's --snapshot.
        "slug": "word-to-pdf-on-mac", "group": "Converting",
        "title": "Convert Word to PDF on Mac, even without Word",
        "desc": "Turn Word, PowerPoint and Excel files into PDFs on a Mac: Save As in Office, Export in Pages, Keynote or Numbers, or one drag with no Office at all.",
        "h1": "Convert Word to PDF on a Mac",
        "tile": "Word to PDF",
        "updated": "2026-12-07",
        "related": ["convert-files-on-mac", "pages-to-word-on-mac", "merge-pdf-on-mac"],
    },
    {
        "slug": "m4a-to-mp3-on-mac", "group": "Video and audio",
        "title": "Convert M4A to MP3 on Mac for free – YummyOrange",
        "desc": "Turn M4A voice memos and songs into MP3 on a Mac: drag, press Shift, let go on MP3. Many files at once, no Music library needed. Or use Apple’s Music app.",
        "h1": "Convert M4A to MP3 on a Mac",
        "short": "Voice memos and M4A songs to MP3, many at once.",
        "tile": "M4A to MP3",
        "updated": "2026-12-05",
        "lede": "To convert M4A to MP3 on a Mac, drag the files, press <strong>⇧ Shift</strong> and let go on <strong>MP3</strong>. Each becomes a 192 kbps MP3 beside the original.",
        "figure_alt": "The Convert wheel open under a dragged M4A voice memo, the pointer on MP3, with WAV, FLAC, OGG, Opus, AIFF and WMA around it.",
        "how": "convert M4A to MP3",
        "steps": [
            "Open YummyOrange from the menu bar.",
            "Drag one M4A or several and press <strong>⇧ Shift</strong>.",
            "Let go on <strong>MP3</strong>. “name.mp3” appears beside each.",
        ],
        "meme": [("Me", "Convert this voice memo to MP3."), ("Music app", "Import it into your library first."), ("YummyOrange", "Shift, MP3. No library.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("Music app", f"Built in, library files only: set MP3 importing, then <strong>File › Convert › Create MP3 Version</strong>. <a href=\"{MUSIC_MP3}\">Apple’s guide</a>."),
            ("VLC", f"Free. <strong>File › Convert / Stream…</strong>, pick an MP3 audio profile. <a href=\"{VLC_CONVERT}\">VideoLAN’s guide</a>."),
            ("Online converters", "Upload, convert, download. No install, but your recordings leave your Mac."),
            ("YummyOrange", "Drag, <strong>⇧ Shift</strong>, <strong>MP3</strong>. Many files at once, straight from Finder."),
        ],
        "more_title": "More an audio file can become",
        "more": [
            "<strong>WAV</strong>, <strong>AIFF</strong> or <strong>FLAC</strong>: no further loss.",
            "<strong>OGG</strong>, <strong>Opus</strong> or <strong>WMA</strong>.",
            "<strong>⌘ Command</strong>: <strong>Trim…</strong>, <strong>Normalize</strong>, <strong>Speed…</strong>, <strong>Compress</strong>.",
        ],
        "faq": [
            ("What quality is the MP3?", "192 kbps, plenty for voice and most music. Like any conversion between lossy formats, it loses a little."),
            ("Does it work with Voice Memos?", "Yes. Drag the recording out of Voice Memos to the desktop, then convert it."),
            ("Can I convert songs bought on iTunes?", "Purchased iTunes songs (DRM-free M4A since 2009) convert. Apple Music downloads and old protected .m4p songs don’t."),
            ("Is the M4A changed?", "No. The MP3 is a new file beside it; if “name.mp3” is taken, it’s “name 2.mp3”."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["video-to-mp3-on-mac", "remove-audio-from-video-on-mac", "convert-files-on-mac"],
    },
    {
        "slug": "remove-audio-from-video-on-mac", "group": "Video and audio",
        "title": "Remove audio from a video on Mac for free – YummyOrange",
        "desc": "Make a silent copy of a video on your Mac: drag it, press Command, let go on Mute. The picture is copied, not re-encoded. Or use QuickTime’s Remove Audio.",
        "h1": "Remove the sound from a video on a Mac",
        "short": "A silent copy of any video, picture untouched.",
        "tile": "Remove audio",
        "updated": "2026-12-05",
        "lede": "To remove the audio from a video on a Mac, drag it, press <strong>⌘ Command</strong> and let go on <strong>Mute</strong>. A silent copy appears beside it, picture untouched.",
        "figure_alt": "The Tools wheel open under a dragged video, the pointer on Mute, with Compress, Trim, Crop, Speed and the other video tools around it.",
        "how": "remove the audio from a video",
        "steps": [
            "Drag one video or several.",
            "Press <strong>⌘ Command</strong> and let go on <strong>Mute</strong>.",
            "“name muted.mp4” appears beside each, without sound.",
        ],
        "meme": [("Me", "I need this clip with no sound."), ("Background music", "Copyright claim incoming."), ("YummyOrange", "Mute. Silent copy, same picture.")],
        "ways_title": "Other ways on a Mac",
        "ways": [
            ("QuickTime Player", f"Built in. Open the video, <strong>Edit › Remove Audio</strong>, then save. One at a time. <a href=\"{QT_REMOVE_AUDIO}\">Apple’s guide</a>."),
            ("iMovie", f"Add the clip, turn its volume to zero, export a new file. <a href=\"{IMOVIE_VOLUME}\">Apple’s guide</a>."),
            ("YummyOrange", "Drag, <strong>⌘ Command</strong>, <strong>Mute</strong>. Several videos at once; the picture is copied, not re-encoded."),
        ],
        "more_title": "Only some of the sound?",
        "more": [
            "<a href=\"bleep-out-words-in-video-on-mac\"><strong>Bleep…</strong></a> covers single words with a tone.",
            "<strong>Extract Audio</strong> keeps only the sound.",
            "<a href=\"video-to-mp3-on-mac\"><strong>MP3</strong></a> on the Convert wheel, for a sound file.",
        ],
        "faq": [
            ("Does muting lower the video quality?", "No. The picture is copied as it is, so it’s quick and loses nothing. Only the sound is left out."),
            ("Is the original changed?", "No. The silent copy, “name muted”, sits beside it in the same format: MP4, MOV, MKV and so on."),
            ("Are subtitles kept?", "No. Only the picture is kept; subtitle tracks go with the sound."),
            ("Can I mute just one part?", "Use <strong>Bleep…</strong> for words, or <strong>Trim…</strong> to cut that part out. <strong>Mute</strong> removes all the sound."),
            ("Is it free?", f"Yes. Free and open source (MIT), <a href=\"{REPO}\">code on GitHub</a>."),
        ],
        "related": ["bleep-out-words-in-video-on-mac", "video-to-mp3-on-mac", "trim-video-on-mac"],
    },
    {
        "slug": "detect-color-of-real-objects-on-mac", "group": "Colors",
        "title": "Detect the color of a real object on a Mac – YummyOrange",
        "desc": "Hold fabric, paint or fruit against the top of your MacBook's screen and get its hex, RGB or OKLCH code. Free, camera off, nothing uploaded.",
        "h1": "Detect the color of a real object on a Mac",
        "tile": "Detect colors",
        "updated": "2026-12-16",
        "related": ["transfer-photos-from-iphone-to-mac", "best-free-photo-editor-for-mac", "crop-image-on-mac"],
    },
    {
        "slug": "talking-ai-avatar-from-photo", "group": "AI",
        "title": "Make a talking AI avatar from one photo, free – YummyOrange",
        "desc": "Turn one photo and your voice into a video of you talking, for $0, on Kaggle or your own Mac.",
        "h1": "Make a talking AI avatar from one photo",
        "tile": "Talking AI avatar",
        "updated": "2026-12-29",
        "related": ["crop-image-on-mac", "trim-audio-on-mac", "compress-files-on-mac"],
    },
    {
        "slug": "edit-video-with-claude", "group": "AI",
        "title": "Edit a talking video with Claude, free skill – YummyOrange",
        "desc": "Give Claude your raw talking video and get back a finished vertical reel, with cuts, captions and a clean voice.",
        "h1": "Edit a talking video with Claude",
        "tile": "Edit a video with Claude",
        "updated": "2027-01-01",
        "related": ["trim-video-on-mac", "compress-video-for-email-on-mac", "talking-ai-avatar-from-photo"],
    },
    {
        "slug": "pattern-interrupt-shots", "group": "Video and audio",
        "title": "30 pattern interrupt shots for Reels, free list – YummyOrange",
        "desc": "30 places to put your phone so people stop scrolling, with a picture of each one, how to film it and a line to put on screen.",
        "h1": "30 pattern interrupt shots for Reels",
        "tile": "30 shots for Reels",
        "updated": "2027-01-01",
        "related": ["edit-video-with-claude", "crop-video-on-mac", "trim-video-on-mac"],
    },
]
BY_SLUG = {g["slug"]: g for g in GUIDES}

# The name on each guide's tile: as short as it can be, since the loop above it shows the job. Newer guides carry
# their own ("tile").
TILE = {
    "edit-pdf-on-mac": "Edit PDF text", "pdf-to-word-on-mac": "PDF to Word", "convert-files-on-mac": "Convert any file",
    "heic-to-jpg-on-mac": "HEIC to JPG", "mov-to-mp4-on-mac": "MOV to MP4", "compress-files-on-mac": "Compress files",
    "trim-video-on-mac": "Trim a video", "video-to-mp3-on-mac": "Video to MP3",
    "download-instagram-videos-on-mac": "Save Instagram videos", "download-tiktok-videos-on-mac": "Save TikTok videos",
    "download-videos-from-links-on-mac": "Save YouTube, X, Threads",
}
# The hub's sections, in order; every guide's "group" is one of these.
GROUPS = ["PDF", "Converting", "Images", "Colors", "Video and audio", "Saving videos from links", "AI", "Comparisons"]
# The home page shows a dozen (it fills its grid of 2, 3 or 4 across); the rest are on the hub.
HOME = ["edit-pdf-on-mac", "pdf-to-word-on-mac", "convert-files-on-mac", "heic-to-jpg-on-mac", "mov-to-mp4-on-mac",
        "compress-files-on-mac", "trim-video-on-mac", "split-video-into-parts-on-mac", "video-to-mp3-on-mac",
        "download-instagram-videos-on-mac", "download-tiktok-videos-on-mac", "download-videos-from-links-on-mac"]
# Each tile's loop (assets/guides/<slug>[-dark].mp4) and still (.webp) come from tools/record-guide-previews.js and
# tools/encode-guide-previews.py; the loop starts at the still's moment, so playing it doesn't jump.
PREVIEW_START = json.loads((pathlib.Path(__file__).resolve().parent / "guide-previews.json").read_text(encoding="utf-8"))
# Each guide's meme (a short chat, drawn by tools/make-memes.js); its size and a hash of the chat it was drawn from.
MEMES_FILE = pathlib.Path(__file__).resolve().parent / "guide-memes.json"
MEME_SIZES_FILE = pathlib.Path(__file__).resolve().parent / "guide-meme-sizes.json"
MEME_SIZES = json.loads(MEME_SIZES_FILE.read_text(encoding="utf-8")) if MEME_SIZES_FILE.exists() else {}


def meme_hash(lines):
    """The same hash make-memes.js keeps, so a changed chat shows up as a stale picture."""
    import hashlib
    return hashlib.sha1(json.dumps([list(l) for l in lines], ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()[:12]


def preview(g):
    """The still (and loop, if there is one) a guide shows: its own, or another guide's when it names one."""
    return g.get("preview", g["slug"])


def tile(g):
    s, p = g["slug"], preview(g)
    a = f"/assets/guides/{p}"
    # A guide whose picture is a still of an app window (no loop recorded) shows just the still.
    loop = (f'<video class="gt-video" muted loop playsinline preload="none" disablepictureinpicture aria-hidden="true" '
            f'data-src="{a}.mp4" data-dark-src="{a}-dark.mp4" data-start="{PREVIEW_START.get(p, 0)}"></video>'
            if (PUBLIC / f"{a[1:]}.mp4").exists() else "")
    return (f'<li><a class="guide-tile" href="/blog/{s}"><span class="gt-media">'
            f'<picture><source srcset="{a}-dark.webp" media="(prefers-color-scheme: dark)">'
            f'<img src="{a}.webp" width="800" height="500" alt="" loading="lazy" decoding="async"></picture>'
            f'{loop}</span><span class="gt-title">{html.escape(g.get("tile") or TILE[s])}</span></a></li>')


def tiles(gs, indent="  "):
    return f'{indent}<ul class="guide-tiles" role="list">\n' + "".join(f"{indent}  {tile(g)}\n" for g in gs) + f"{indent}</ul>\n"


def ld(obj):
    return '<script type="application/ld+json">' + json.dumps(obj, ensure_ascii=False, separators=(",", ":")) + "</script>"


def text(s):
    """Plain text of an HTML fragment (for JSON-LD and llms.txt)."""
    return html.unescape(re.sub(r"<[^>]+>", "", s))


def blog_meta(slug):
    """Frontmatter of the claude-blog article for a guide, or {} if the guide has none."""
    md = BLOG / slug / f"{slug}.md"
    if not md.exists():
        return {}
    head = md.read_text(encoding="utf-8").split("\n---", 1)[0]
    return {k.strip(): v.strip().strip('"') for k, v in (l.split(":", 1) for l in head.splitlines()[1:] if ":" in l)}


def updated(g):
    meta = blog_meta(g["slug"])
    return meta.get("lastUpdated") or meta.get("date") or g.get("updated", TODAY)


def long_date(iso):
    d = datetime.date.fromisoformat(iso)
    return f"{d.day} {d:%B %Y}"


def head(title, desc, path, extra="", author=None):
    url = f"{SITE}/{path}".rstrip("/") if path else f"{SITE}/"
    byline = f'\n  <meta name="author" content="{html.escape(author)}">' if author else ""
    return f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
  <title>{html.escape(title)}</title>
  <meta name="description" content="{html.escape(desc)}">{byline}
  <link rel="canonical" href="{url}">
  <meta name="color-scheme" content="light dark">
  <meta name="theme-color" content="#FBF8F5" media="(prefers-color-scheme: light)">
  <meta name="theme-color" content="#141113" media="(prefers-color-scheme: dark)">
  <meta property="og:type" content="article">
  <meta property="og:site_name" content="YummyOrange">
  <meta property="og:title" content="{html.escape(title)}">
  <meta property="og:description" content="{html.escape(desc)}">
  <meta property="og:url" content="{url}">
  <meta property="og:image" content="{SITE}/assets/og-image.jpg">
  <meta property="og:image:width" content="1200">
  <meta property="og:image:height" content="630">
  <meta name="twitter:card" content="summary_large_image">
  <link rel="icon" type="image/png" sizes="64x64" href="/assets/favicon-64.png">
  <link rel="apple-touch-icon" href="/assets/apple-touch-icon.png">
  <link rel="stylesheet" href="/css/site.css">
  <script src="/js/config.js"></script>
  <script src="/js/analytics.js" defer></script>
  {extra}
</head>
<body>
<a class="skip-link" href="#main">Skip to content</a>
<header class="topbar">
  <div class="wrap topbar-inner">
    <a class="brand" href="/" aria-label="YummyOrange home">
      <img src="/assets/icon-256.webp" width="28" height="28" alt="">
      <span>YummyOrange</span>
    </a>
    <nav class="topnav" aria-label="Site">
      <a class="nav-keep" href="/blog">Blog</a>
      <a href="/#faq">Questions</a>
    </nav>
    <a class="btn btn-small" href="/downloads/YummyOrange.dmg" data-download><span class="dl-ready">Download</span></a>
  </div>
</header>
"""


FOOT = """
<footer class="footer">
  <div class="wrap footer-inner">
    <a class="brand" href="/"><img src="/assets/icon-256.webp" width="24" height="24" alt="" loading="lazy"><span>YummyOrange</span></a>
    <nav class="footer-links" aria-label="Footer">
      <a href="/#download">Download</a>
      <a href="/blog">Blog</a>
      <a href="/release-notes">Release notes</a>
      <a href="/about">About</a>
      <a href="/privacy">Privacy policy</a>
      <a href="/#faq">Questions</a>
      <a data-config-mailto="supportEmail" hidden>Talk to the founder</a>
      <a href="https://github.com/furqan4545/yummyorange">GitHub</a>
    </nav>
    <nav class="footer-compare" aria-label="Compare">
      <span>Compare</span>
      <a href="/blog/tangerine-vs-yummyorange">Tangerine vs YummyOrange</a>
      <a href="/blog/tangerine-alternative">Tangerine alternatives</a>
      <a href="/blog/permute-alternative">Permute alternatives</a>
      <a href="/blog/best-free-file-converter-for-mac">Best free converters</a>
    </nav>
    <p class="footer-legal"><span>© 2026 <a href="https://epoxlab.com">Epoxlab LLC</a>, maker of YummyOrange.</span> <span>Mac and macOS are trademarks of Apple Inc.</span></p>
  </div>
</footer>
<script src="/js/site.js" defer></script>
</body>
</html>
"""

CTA = f"""  <div class="guide-cta">
    <a class="btn" href="/downloads/YummyOrange.dmg" data-download><span class="dl-ready">Download YummyOrange</span></a>
    <p>{FACTS}</p>
  </div>
"""


def crumbs_ld(items):
    return {"@context": "https://schema.org", "@type": "BreadcrumbList",
            "itemListElement": [{"@type": "ListItem", "position": i + 1, "name": n, "item": u} for i, (n, u) in enumerate(items)]}


def faq_ld(pairs):
    return {"@context": "https://schema.org", "@type": "FAQPage",
            "mainEntity": [{"@type": "Question", "name": q, "acceptedAnswer": {"@type": "Answer", "text": text(a)}} for q, a in pairs]}


def guide_page(g):
    url, s = f"{SITE}/blog/{g['slug']}", g["slug"]
    page = {"@context": "https://schema.org", "@type": "WebPage", "@id": url, "url": url, "name": g["title"],
            "description": g["desc"], "about": {"@id": APP_ID}, "dateModified": updated(g), "inLanguage": "en",
            "author": ORG, "publisher": ORG}
    if g.get("figure_alt"):
        page["primaryImageOfPage"] = {"@type": "ImageObject", "url": f"{SITE}/assets/guides/{preview(g)}.webp",
                                      "width": 800, "height": 500, "caption": g["figure_alt"]}
    data = [crumbs_ld([("YummyOrange", f"{SITE}/"), ("Blog", f"{SITE}/blog"), (g["h1"], url)]), faq_ld(g["faq"]), page]
    out = [head(g["title"], g["desc"], f"blog/{s}", "\n  ".join(ld(d) for d in data), author=ORG["name"])]
    out.append('\n<main id="main" class="wrap doc-page guide">\n')
    out.append(f'  <nav class="crumbs" aria-label="Breadcrumb"><a href="/blog">Blog</a> <span aria-hidden="true">›</span> <span aria-current="page">{html.escape(g["group"])}</span></nav>\n')
    out.append(f'  <h1>{html.escape(g["h1"])}</h1>\n')
    out.append(f'  <p class="doc-meta">Last changed <time datetime="{updated(g)}">{long_date(updated(g))}</time></p>\n')
    out.append(f'  <p class="doc-lede">{g["lede"]}</p>\n')
    out.append(CTA)
    if g.get("figure_alt"):
        a = f"/assets/guides/{preview(g)}"
        loop = ""
        if (PUBLIC / f"{a[1:]}.mp4").exists():
            loop = (f'<video class="gt-video" muted loop playsinline preload="none" disablepictureinpicture aria-hidden="true" '
                    f'data-src="{a}.mp4" data-dark-src="{a}-dark.mp4" data-start="{PREVIEW_START.get(preview(g), 0)}"></video>'
                    '<button class="video-toggle gt-toggle" type="button" hidden>Pause</button>')
        out.append(f'  <figure class="guide-figure"><span class="gt-media"><picture><source srcset="{a}-dark.webp" media="(prefers-color-scheme: dark)">'
                   f'<img src="{a}.webp" width="800" height="500" alt="{html.escape(g["figure_alt"])}" decoding="async"></picture>{loop}</span></figure>\n')
    out.append(f'\n  <h2>How to {g["how"]} on a Mac</h2>\n  <ol class="steps">\n')
    out += [f"    <li>{st}</li>\n" for st in g["steps"]]
    out.append("  </ol>\n")
    if g.get("meme"):
        m, size = f"/assets/guides/{s}-meme", MEME_SIZES[s]
        alt = "A chat. " + " ".join(f"{who}: {said}" for who, said in g["meme"])
        out.append(f'\n  <figure class="guide-meme"><picture><source srcset="{m}-dark.webp" media="(prefers-color-scheme: dark)">'
                   f'<img src="{m}.webp" width="{size["w"] // 2}" height="{size["h"] // 2}" alt="{html.escape(alt)}" loading="lazy" decoding="async"></picture></figure>\n')
    if g.get("ways"):
        out.append(f'\n  <h2>{html.escape(g["ways_title"])}</h2>\n  <div class="guide-table-wrap"><table class="guide-table guide-ways">\n'
                   '    <thead><tr><th scope="col">Way</th><th scope="col">How, and when it fits</th></tr></thead>\n    <tbody>\n')
        out += [f'      <tr><th scope="row">{html.escape(w)}</th><td>{d}</td></tr>\n' for w, d in g["ways"]]
        out.append("    </tbody>\n  </table></div>\n")
    if g.get("table"):
        # Cells are plain text unless the guide says they hold links ("table_html").
        cell = (lambda c: c) if g.get("table_html") else html.escape
        h1, h2 = g.get("table_head", ("Drop a…", "and get"))
        out.append(f'\n  <h2>{html.escape(g.get("table_title", "Every format, at a glance"))}</h2>\n  <div class="guide-table-wrap"><table class="guide-table">\n'
                   f'    <thead><tr><th scope="col">{html.escape(h1)}</th><th scope="col">{html.escape(h2)}</th></tr></thead>\n    <tbody>\n')
        out += [f"      <tr><th scope=\"row\">{cell(a)}</th><td>{cell(b)}</td></tr>\n" for a, b in g["table"]]
        out.append("    </tbody>\n  </table></div>\n")
    if g.get("more"):
        out.append(f'\n  <h2>{html.escape(g["more_title"])}</h2>\n  <ul class="doc-list">\n')
        out += [f"    <li>{m}</li>\n" for m in g["more"]]
        out.append("  </ul>\n")
    out.append('\n  <h2>Questions</h2>\n  <div class="faq">\n')
    for q, a in g["faq"]:
        out.append(f"    <details>\n      <summary>{html.escape(q)}</summary>\n      <p>{a}</p>\n    </details>\n")
    out.append("  </div>\n")
    out.append('\n  <h2>More posts</h2>\n')
    out.append(tiles([BY_SLUG[s] for s in g["related"]]))
    out.append('  <p class="guide-all"><a href="/blog">All posts</a></p>\n</main>\n')
    out.append(FOOT)
    # links between guides are written as plain slugs
    return re.sub(r'href="([a-z0-9-]+)"', lambda m: f'href="/blog/{m.group(1)}"' if m.group(1) in BY_SLUG else m.group(0), "".join(out))


def hub_order():
    return [g for name in GROUPS for g in GUIDES if g["group"] == name]


def hub_page():
    title = "Blog: convert, edit, compress and download files on a Mac – YummyOrange"
    desc = "Step-by-step guides for everyday file jobs on a Mac with YummyOrange: edit PDF text, PDF to Word, HEIC to JPG, MOV to MP4, compress, trim, and save videos from Instagram, TikTok and YouTube."
    data = [crumbs_ld([("YummyOrange", f"{SITE}/"), ("Blog", f"{SITE}/blog")]),
            {"@context": "https://schema.org", "@type": "ItemList", "name": "YummyOrange blog",
             "itemListElement": [{"@type": "ListItem", "position": i + 1, "url": f"{SITE}/blog/{g['slug']}", "name": g["h1"]} for i, g in enumerate(hub_order())]}]
    out = [head(title, desc, "blog", "\n  ".join(ld(d) for d in data))]
    out.append('\n<main id="main" class="wrap doc-page guide">\n  <h1>Blog</h1>\n')
    for name in GROUPS:
        gs = [g for g in GUIDES if g["group"] == name]
        if gs:
            out.append(f'\n  <h2>{html.escape(name)}</h2>\n')
            out.append(tiles(gs))
    out.append("\n" + CTA)
    out.append("</main>\n")
    out.append(FOOT)
    return "".join(out)


def sitemap():
    pages = ([("", "1.0", TODAY), ("blog", "0.8", TODAY)] + [(f"blog/{g['slug']}", "0.8", updated(g)) for g in GUIDES]
             + [("release-notes", "0.5", TODAY), ("about", "0.4", TODAY), ("privacy", "0.3", TODAY), ("licenses/ffmpeg", "0.2", TODAY)])
    rows = "".join(f"  <url><loc>{SITE}/{p}</loc><lastmod>{d}</lastmod><priority>{pr}</priority></url>\n" for p, pr, d in pages)
    return f'<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n{rows}</urlset>\n'


ROBOTS = f"""# yummyorange.com: everything here is public, and search engines and AI assistants are welcome to read it.
User-agent: *
Allow: /

# Named so it's clear they are welcome (AI search and assistants).
User-agent: GPTBot
User-agent: OAI-SearchBot
User-agent: ChatGPT-User
User-agent: ClaudeBot
User-agent: Claude-SearchBot
User-agent: Claude-User
User-agent: PerplexityBot
User-agent: Perplexity-User
User-agent: Google-Extended
User-agent: Applebot-Extended
User-agent: Bingbot
User-agent: DuckAssistBot
User-agent: Meta-ExternalAgent
User-agent: MistralAI-User
Allow: /

Sitemap: {SITE}/sitemap.xml
"""


def llms_txt():
    lines = [
        "# YummyOrange",
        "",
        "> YummyOrange is a free, open-source (MIT) menu-bar app for the Mac that converts, edits, compresses and downloads files with one gesture: start dragging a file (or a link from a browser), press a modifier key, and a wheel of options opens under the pointer; let go on one and the new file is saved next to the original. Made by Epoxlab LLC. macOS 13 Ventura or later, Apple silicon, about 7 MB. Everything runs on the Mac; files are never uploaded.",
        "",
        "Key facts:",
        "- Price: free. Licence: MIT. Source: https://github.com/furqan4545/yummyorange",
        "- Download: https://yummyorange.com/downloads/YummyOrange.dmg (notarized by Apple; updates itself)",
        "- The gesture: drag a file, press ⇧ Shift (Convert wheel: file formats), ⌘ Command (Tools wheel: compress, edit, trim, PDF tools) or ⌥ Option (Actions wheel: copy, AirDrop, zip, move).",
        "- Results are saved next to the original as new files; the original is never changed. New files, and every screenshot you take, hang on the Clothesline, a line of cards under the MacBook notch; new files can go on a shelf instead.",
        "- Converts images (JPG, PNG, HEIC, WebP, TIFF, AVIF, GIF, BMP, PDF), video (MP4, MOV, MKV, WebM, AVI, WMV, GIF, MP3), audio (MP3, M4A, WAV, FLAC, OGG, Opus, AIFF, WMA), PDF (to DOCX, TXT, Markdown, EPUB, PPTX, XLSX, PNG, JPG, SVG), documents (DOCX, DOC, RTF, HTML, TXT, Markdown, ODT, Pages to PDF and each other), spreadsheets (XLSX, XLS, ODS, CSV, TSV), slides (PPTX, PPT) and subtitles (SRT, VTT).",
        "- PDF tools: Edit PDF (change a line's text in place in its own font, add text), Organize pages, Merge, Split Pages, Compress, Compress to a size, Add/Remove Password, PDF/A, Extract Text (with OCR).",
        "- Image tools: Compress, Compress to a size, Resize, Crop, Annotate, Redact, Add Background, Remove background, Strip Metadata, Read QR Code, Collage, Make PDF.",
        "- Tools menu (in the menu-bar menu): Detect Colors reads the color of a real object held against the top of a MacBook's screen with the light sensor beside the camera (camera off) and gives its hex, RGB or OKLCH code; it tells a phone screen from an object. Detected Colors keeps every color read. Needs a MacBook with True Tone.",
        "- Video and audio tools: frame-accurate Trim, Split, Merge, Crop, Speed, Mute, Extract Audio, Normalize, Bleep, Redact, Snapshot, Visualize.",
        "- Saves videos or their sound (MP4, MP3, M4A, WAV) from links to YouTube, X (Twitter), Instagram, TikTok and Threads: drag the address out of the browser's address bar, press ⇧ Shift, let go on a format; the file goes to Downloads. Uses yt-dlp, downloaded once with the user's consent.",
        "- Privacy: the app has no account, no analytics and sends nothing about the user or their files. The website uses PostHog analytics.",
        "",
        "## Blog",
        "",
    ]
    for g in GUIDES:
        meta = blog_meta(g["slug"])
        lines.append(f"- [{meta.get('title') or g['h1']}]({SITE}/blog/{g['slug']}): {meta.get('description') or text(g['desc'])}")
    lines += [
        "",
        "## More",
        "",
        f"- [Home page, with live demos and questions]({SITE}/): what YummyOrange does and how the wheel works",
        f"- [Release notes]({SITE}/release-notes): every version and what changed",
        f"- [About]({SITE}/about): who writes the guides, how each one is researched, written and checked, and how to report a mistake",
        f"- [Privacy policy]({SITE}/privacy): what the app and the website do with data",
        "- [Source code on GitHub](https://github.com/furqan4545/yummyorange)",
        "",
    ]
    return "\n".join(lines)


def home_ld(page):
    """The home page's structured data: who makes it, the app itself (version from js/config.js), and its questions,
    taken from the page's own FAQ so the two never disagree."""
    config = (PUBLIC / "js" / "config.js").read_text(encoding="utf-8")
    version = re.search(r'version:\s*"([^"]+)"', config).group(1)
    faq_html = page[page.index('id="faq"'):]
    faq = [(text(q).strip(), re.sub(r"\s+", " ", text(a)).strip())
           for q, a in re.findall(r"<details[^>]*>\s*<summary[^>]*>(.*?)</summary>(.*?)</details>", faq_html, re.S)]
    org = {"@type": "Organization", "@id": f"{SITE}/#org", "name": "Epoxlab LLC", "url": "https://epoxlab.com",
           "brand": {"@type": "Brand", "name": "YummyOrange"}}
    app = {
        "@type": "SoftwareApplication", "@id": APP_ID, "name": "YummyOrange", "url": f"{SITE}/",
        "description": "A free, open-source menu-bar app for the Mac: start dragging a file (or a link from a browser), press a key, and a wheel of formats and tools opens under the pointer. Converts images, video, audio, PDFs and documents, edits PDF text, compresses, trims, and saves videos from YouTube, X, Instagram, TikTok and Threads.",
        "applicationCategory": "UtilitiesApplication", "operatingSystem": "macOS 13 Ventura or later (Apple silicon)",
        "softwareVersion": version, "fileSize": "7 MB", "downloadUrl": f"{SITE}/downloads/YummyOrange.dmg",
        "releaseNotes": f"{SITE}/release-notes", "image": f"{SITE}/assets/icon-256.webp", "screenshot": f"{SITE}/assets/og-image.jpg",
        "isAccessibleForFree": True, "license": "https://opensource.org/licenses/MIT",
        "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
        "author": {"@id": f"{SITE}/#org"}, "publisher": {"@id": f"{SITE}/#org"},
        # The app's own pages elsewhere (checked 5 December 2026): its code, and its listings in two Mac app directories.
        "sameAs": ["https://github.com/furqan4545/yummyorange", "https://macnative.io/apps/yummyorange",
                   "https://www.macosmenubar.com/yummyorange"],
        "featureList": [
            "Convert images: JPG, PNG, HEIC, WebP, TIFF, AVIF, GIF, BMP, PDF",
            "Convert video: MP4, MOV, MKV, WebM, AVI, WMV, GIF, MP3",
            "Convert audio: MP3, M4A, WAV, FLAC, OGG, Opus, AIFF",
            "PDF to Word (DOCX), TXT, Markdown, EPUB, PPTX, XLSX and images",
            "Edit PDF text in the PDF's own font; organize, merge, split, compress and password-protect PDFs",
            "Compress files, or compress to a size in MB",
            "Frame-accurate video and audio trimming, splitting and merging",
            "Save videos or their sound from YouTube, X, Instagram, TikTok and Threads links",
            "Everything runs on the Mac; nothing is uploaded",
        ],
    }
    site = {"@type": "WebSite", "@id": f"{SITE}/#site", "url": f"{SITE}/", "name": "YummyOrange", "publisher": {"@id": f"{SITE}/#org"}}
    faq_page = {"@type": "FAQPage", "mainEntity": [{"@type": "Question", "name": q, "acceptedAnswer": {"@type": "Answer", "text": a}} for q, a in faq]}
    return ld({"@context": "https://schema.org", "@graph": [org, site, app, faq_page]}), len(faq)


def home_guides():
    return f"""<section class="section wrap guides-home" id="guides" aria-labelledby="guides-title">
    <header class="section-head">
      <h2 id="guides-title">Blog</h2>
    </header>
{tiles([BY_SLUG[s] for s in HOME], "    ")}    <p class="guide-all"><a href="/blog">All {len(GUIDES)} posts</a></p>
  </section>"""


def update_home():
    path = PUBLIC / "index.html"
    page = path.read_text(encoding="utf-8")
    data, n = home_ld(page)
    page = re.sub(r"<!-- ld:start \(tools/make-guides.py\) -->.*?<!-- ld:end -->",
                  lambda _: f"<!-- ld:start (tools/make-guides.py) -->{data}<!-- ld:end -->", page, flags=re.S)
    page = re.sub(r"<!-- guides:start \(tools/make-guides.py\) -->.*?<!-- guides:end -->",
                  lambda _: f"<!-- guides:start (tools/make-guides.py) -->\n  {home_guides()}\n  <!-- guides:end -->", page, flags=re.S)
    path.write_text(page, encoding="utf-8")
    return n


def check():
    """Stops before writing anything if a guide points at something that isn't there."""
    problems = []
    for g in GUIDES:
        s = g["slug"]
        if g["group"] not in GROUPS: problems.append(f"{s}: group {g['group']!r} isn't in GROUPS")
        if s not in TILE and not g.get("tile"): problems.append(f"{s}: no tile name (TILE, or the guide's \"tile\")")
        problems += [f"{s}: related {r!r} isn't a guide" for r in g["related"] if r not in BY_SLUG or r == s]
        for f in (f"{preview(g)}.webp", f"{preview(g)}-dark.webp"):
            if not (PUBLIC / "assets" / "guides" / f).exists(): problems.append(f"{s}: no assets/guides/{f}")
        # Long ones still work; search results just cut them short. New guides should stay inside these.
        if g.get("meme"):
            size = MEME_SIZES.get(s)
            have = all((PUBLIC / "assets" / "guides" / f"{s}-meme{d}.webp").exists() for d in ("", "-dark"))
            if not size or not have or size["hash"] != meme_hash(g["meme"]):
                problems.append(f"{s}: meme picture missing or out of date (run: NODE_PATH=\"$(npm root -g)\" node tools/make-memes.js)")
            if g["meme"][-1][0] != "YummyOrange": problems.append(f"{s}: a meme ends with YummyOrange")
        if len(g["title"]) > 65 or len(g["desc"]) > 170:
            print(f"note: {s}: title {len(g['title'])} and description {len(g['desc'])} characters (results show about 60 and 155)")
    problems += [f"HOME: {h!r} isn't a guide" for h in HOME if h not in BY_SLUG]
    if problems:
        raise SystemExit("make-guides: nothing written\n  " + "\n  ".join(problems))


def main():
    # The chats go out first, so make-memes.js can draw any that check() then finds missing.
    MEMES_FILE.write_text(json.dumps({g["slug"]: [list(l) for l in g["meme"]] for g in GUIDES if g.get("meme")},
                                     ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    check()
    (PUBLIC / "blog").mkdir(exist_ok=True)
    for g in GUIDES:
        if blog_meta(g["slug"]):
            continue  # written by build-blog.py from the claude-blog article
        (PUBLIC / "blog" / f"{g['slug']}.html").write_text(guide_page(g), encoding="utf-8")
    (PUBLIC / "blog" / "index.html").write_text(hub_page(), encoding="utf-8")
    (PUBLIC / "sitemap.xml").write_text(sitemap(), encoding="utf-8")
    (PUBLIC / "robots.txt").write_text(ROBOTS, encoding="utf-8")
    (PUBLIC / "llms.txt").write_text(llms_txt(), encoding="utf-8")
    questions = update_home()
    print(f"wrote {len(GUIDES)} posts, blog/index.html, sitemap.xml, robots.txt, llms.txt; home page: guides list and structured data ({questions} questions)")


if __name__ == "__main__":
    main()
