---
title: "How to Remove Metadata and Location From Photos on a Mac"
description: "Remove GPS location and other metadata from photos on a Mac with Preview, Photos, ExifTool or a free app. Also covers videos, PDFs and how to check it's gone."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/remove-metadata-on-mac"
slug: "remove-metadata-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A MacBook Air laptop and a camera lying together on an office desk."
tags: ["remove metadata", "EXIF", "photo privacy", "GPS location", "Mac", "PDF metadata"]
lastUpdated: "2026-12-06"
---

To remove the location from a photo on a Mac, open it in Preview and choose **Tools > Show Inspector**. Click the **(i)** tab, then **GPS > Remove Location Info**, and save. The GPS coordinates go, but the date and camera model stay ([Intego](https://www.intego.com/mac-security-blog/how-to-remove-gps-location-data-from-photos-on-iphone-or-mac/)). To wipe everything, use a free app or ExifTool (Methods 3 and 4).

A photo's location sits in its EXIF data as latitude, longitude, altitude and a GPS timestamp ([ExifTool GPS tags](https://exiftool.org/TagNames/GPS.html)). Videos and PDFs hold metadata too, from GPS tracks to the author's name.

![Meme of a Sidney Paget drawing of Sherlock Holmes closely examining his walking stick, captioned 'Your harmless sunset pic' above and 'GPS: your exact front door' below.](meme-holmes-gps.jpg)

*Base image: [“Houn-01”](https://commons.wikimedia.org/wiki/File:Houn-01.jpg) by Sidney Paget (1901), public domain, via Wikimedia Commons; caption added.*

> **Key Takeaways**
>
> - **Location only, one photo:** in Preview, choose Tools > Show Inspector > (i) > GPS > Remove Location Info.
> - **From your Photos library:** use File > Export with Location Information unticked. Export Unmodified Original has no such box.
> - **Date, camera and GPS together:** use a free drag-and-drop app or ExifTool.
> - **Hidden isn't deleted:** Photos' Hide Location and Lockdown Mode don't strip the file. Lockdown Mode only leaves the location out when you share, and unmodified originals keep it.
> - **PDFs carry names too:** ExifTool's PDF edits stay recoverable until you rewrite the file with qpdf.
> - **Check before you share:** if Preview's Tools > Show Location Info is greyed out, the file has no location.

## Which method should you use?

Choose by what has to go: only the location, or every detail.

<!-- UNIQUE INSIGHT: The table puts "hide" next to "delete" and shows what each method keeps. The research packet found that ranking pages only partly explain the difference between hiding and deleting. -->

| Method | Removes | Keeps | Your original |
|---|---|---|---|
| Preview | GPS location | Date, camera model | Changed when you save |
| Photos export | Location | Other details | Untouched in your library |
| Photos Hide Location | Nothing (it only hides it) | Everything | Unchanged |
| ExifTool `-gps:all=` | EXIF GPS tags (add `-xmp:geotag=` for the XMP copy) | Everything else | Kept as an `_original` backup |
| ExifTool `-all=` | All metadata | Image data | Kept as an `_original` backup |
| Free drag-and-drop app | All EXIF, TIFF, IPTC and XMP | The picture | Untouched, with a clean copy beside it |

## Method 1: Preview (location only)

Preview comes with every Mac and can delete a photo's GPS location in a few clicks.

1. Open the photo in Preview.
2. Choose **Tools > Show Inspector** (Command-I).
3. Click the **(i)** tab, then **GPS**.
4. Click **Remove Location Info**.
5. Save the file (Command-S).

**Check:** choose **Tools > Show Location Info**. If it's greyed out, no location is left ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw19865/mac)).

- **Want to keep the original?** Choose File > Duplicate first and edit the copy. Saving changes the file you opened.
- **Not in Apple's guide:** Apple doesn't document this button. We checked that it is in Preview's Inspector on macOS 27.2 (December 2026), and the steps match [Intego](https://www.intego.com/mac-security-blog/how-to-remove-gps-location-data-from-photos-on-iphone-or-mac/).

## Method 2: Photos (pictures in your library)

Photos can leave the location out of the copies you export, while the photos in your library keep it.

1. Select the photos.
2. Choose **File > Export > Export [number] Photos**.
3. **Make sure Location Information is unticked.**
4. Click **Export** and choose a folder.

**Check:** open one exported copy in Preview and choose Tools > Show Location Info.

- **Skip Export Unmodified Original.** It has no Location box. Its only metadata option is Export IPTC as XMP, so the original file goes out with its GPS data ([Macworld](https://www.macworld.com/article/351888/how-to-remove-location-data-in-shared-photos.html), [Apple Photos User Guide](https://support.apple.com/guide/photos/pht6e157c5f/mac)).
- **Leave location off every share:** go to **Photos > Settings > General** and, under Sharing, untick **Include location information**. Apple says it applies "when sharing or exporting the photos" from Photos ([Apple](https://support.apple.com/guide/photos/pht5156cc968/mac)). It doesn't cover files you share from outside Photos. On older macOS, it's in Preferences as "Include location information for published items".
- **Not in Apple's guide:** Apple's export guide doesn't name the Location Information box. We checked that it is in the Export dialog on macOS 27.2 (December 2026). In Eclectic Light's test, macOS left the box unticked by default, and the exported images had all location data removed ([Eclectic Light](https://eclecticlight.co/2026/06/08/how-does-lockdown-mode-affect-location-data/)).

## Method 3: A free app for photos, videos and PDFs

YummyOrange is a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB. To use it, drag the files, press Command and drop them on Strip Metadata.

1. Select the photos, videos or PDFs. Each drag takes one kind of file.
2. Start dragging them.
3. Press **⌘ Command**. The Tools wheel opens under the pointer.
4. Let go on **Strip Metadata**.

**Check:** a clean copy, like "IMG_0412 clean.heic", appears beside each file. The original keeps its details.

![A photo is being dragged on a Mac with the Tools wheel open under the pointer, which rests on Strip Metadata, while Compress, Resize, Crop and Redact sit around it.](app-demo.gif)

- **Photos:** the location, date taken, camera and lens all go, along with all EXIF, TIFF, IPTC and XMP data.
- **Quality:** JPEG and HEIC files are re-saved at 95%, and PNG loses nothing. RAW and WebP files come out as PNG.
- **Many at once:** select a whole batch and drag it in one go.
- **Private:** everything runs on your Mac, and nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 4: ExifTool in Terminal (lossless)

ExifTool is a free command-line tool. It edits metadata without touching the image data, and the file can end up smaller ([ExifTool FAQ](https://exiftool.org/faq.html)). Get it from [exiftool.org](https://exiftool.org) and open Terminal. Type a command without the file name, add a space, then drag the photo into the window.

```bash
# Remove the location (EXIF GPS tags and the XMP copy)
exiftool -gps:all= -xmp:geotag= photo.jpg

# Remove all metadata
exiftool -all= photo.jpg
```

**Check:** rerun `exiftool -a -G1 "-gps*" photo.jpg`. Nothing should print.

- **Why two tags:** `-gps:all=` removes the EXIF GPS tags but not the separate XMP copy, which `-xmp:geotag=` deletes ([ExifTool docs](https://exiftool.org/exiftool_pod.html)).
- **Backups:** ExifTool keeps the untouched file as `photo.jpg_original`. Its docs say `-overwrite_original` "should only be used if you already have separate backup copies".
- **Safest default:** the location command removes only GPS tags, so colour and rotation stay.
- **Colour:** `-all=` also deletes the colour space information. To keep the colour profile on a folder of JPEGs, use ExifTool's FAQ command: `exiftool -ext jpg -all= --icc_profile:all -tagsfromfile @ -colorspacetags FOLDER`.
- **Rotation:** `-all=` also drops the rotation tag, so a photo can turn sideways. `exiftool -all= -tagsfromfile @ -exif:Orientation photo.jpg` copies the tag back. Test it on a copy first.
- **RAW files:** never run `-all=` on them. DNG is the exception ([ExifTool docs](https://exiftool.org/exiftool_pod.html)).

## Videos: check and strip the location

Videos can carry a location too, sometimes in separate data tracks.

- **Check:** `exiftool -ee -G3 "-gps*" video.mov` lists the GPS tags, including ones in embedded tracks.
- **Strip without re-encoding:** in the app from Method 3, drag the videos, press ⌘ Command and let go on Strip Metadata. The copy loses the location, the date and data tracks such as GoPro's GPS. The video isn't re-encoded.
- **Drone footage:** subtitles stay, and some DJI drones store GPS in them. Those clips can still show where they were shot.
- **Converting too?** [Convert MOV to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac) first, then strip the MP4.
- **Faces or number plates in shot?** Metadata covers only the hidden details, so [blur part of the video](https://yummyorange.com/blog/blur-part-of-video-on-mac) as well.

## PDFs: remove the author's name and more

A PDF can store the author's name, the title, the creation date, keywords and the software that made it ([Adobe](https://www.adobe.com/acrobat/hub/remove-metadata-pdf.html)).

macOS can do part of the job. When you save a PDF from the Print dialog, you can edit four fields: Title, Author, Subject and Keywords ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/save-a-document-as-a-pdf-on-mac-mchlp1531/15.0/mac/15.0)).

1. Open the PDF and choose **File > Print**.
2. Click the **PDF** menu and choose **Save as PDF**.
3. Clear or edit Title, Author, Subject and Keywords.
4. Click **Save**.

<!-- UNIQUE INSIGHT: ExifTool's PDF edits are reversible and qpdf removes the old data. The research packet found no competing page that warns about this. -->

- **Acrobat:** File > Document Properties lets you edit or delete the fields ([Adobe](https://www.adobe.com/acrobat/hub/remove-metadata-pdf.html)). Sanitize and Remove Hidden Information need Acrobat Pro, Premium or Studio ([Adobe Experience League](https://experienceleague.adobe.com/en/docs/document-cloud-learn/acrobat-learning/advanced-tasks/redact?lang=en)).
- **The free app:** Strip Metadata removes the title, author, subject, keywords, the app the PDF came from, and the names and dates on comments. Pages, links and bookmarks stay.
- **ExifTool trap:** ExifTool edits PDFs with an "incremental update technique", so the old metadata stays in the file and the edit can be reversed. Its docs call this a "potential security problem" ([ExifTool PDF tags](https://exiftool.org/TagNames/PDF.html)). Afterwards, rewrite the file with `qpdf --linearize in.pdf out.pdf`. qpdf doesn't come with macOS, so install it first with `brew install qpdf` ([Homebrew](https://formulae.brew.sh/formula/qpdf)).
- **Visible text stays:** names typed on the pages aren't metadata. To change them, [edit the PDF text](https://yummyorange.com/blog/edit-pdf-on-mac).
- **Sending it?** [Add a password](https://yummyorange.com/blog/password-protect-pdf-on-mac) as well.

## How do you check the location is gone?

Open the file in Preview and choose **Tools > Show Location Info**. If it's greyed out, the file has no location ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw19865/mac)).

- **See every tag that's left:** `exiftool photo.jpg`.
- **HEIC photos:** they can store the location twice, in Exif and in XMP ([Eclectic Light](https://eclecticlight.co/2026/06/04/stop-your-photos-revealing-your-location/)). `exiftool -a -G1 "-gps*" photo.heic` lists each copy and where it's stored.
- **In Photos:** the Places album shows which photos in your library have a location ([Apple personal safety guide](https://support.apple.com/guide/personal-safety/ips0d7a5df82)).

## Hidden isn't deleted: mistakes that leave the location in

- **Using Hide Location in Photos:** **Image > Location > Hide Location** hides the place without deleting it, and **Revert to Original Location** brings it back ([Apple Photos User Guide](https://support.apple.com/guide/photos/phta4e5a733f/mac), [Eclectic Light](https://eclecticlight.co/2026/06/04/stop-your-photos-revealing-your-location/)). Export with Location Information unticked instead.
- **Counting on Lockdown Mode:** Apple says location is left out by default when you share photos ([Apple](https://support.apple.com/guide/platform-support/supd3139bab8)). Eclectic Light tested an iPhone 15 Pro (iOS 26.5) and a Mac (macOS 26.5.1) in Lockdown Mode. Photos shot on the iPhone still held full location data, and unmodified original exports kept all their metadata. Normal exports followed the Location Information setting and dropped the location ([Eclectic Light](https://eclecticlight.co/2026/06/08/how-does-lockdown-mode-affect-location-data/)).
- **Trusting the app you send with:** messaging apps, social networks and websites each handle metadata differently ([Intego](https://www.intego.com/mac-security-blog/how-to-remove-gps-location-data-from-photos-on-iphone-or-mac/)). Strip the file before you send it.
- **Assuming a converted copy is clean:** in the app from Method 3, converting to JPG, PNG or HEIC keeps the location, and so do Compress, Half Size and Rotate. Only Strip Metadata removes it. So [convert HEIC to JPG](https://yummyorange.com/blog/heic-to-jpg-on-mac) first, then strip the copy, and check converted copies from any tool.

## Stop new iPhone photos from saving a location

On your iPhone, open **Settings > Privacy & Security > Location Services > Camera** and choose **Never** ([Eclectic Light](https://eclecticlight.co/2026/06/04/stop-your-photos-revealing-your-location/)). Photos you already took keep their location, so strip those with one of the methods above.

## FAQ

### Does removing metadata lower photo quality?

It depends on the tool.

- **ExifTool:** no. It leaves the image data alone ([ExifTool FAQ](https://exiftool.org/faq.html)).
- **Photos export:** it writes a new file at the JPEG Quality you choose ([Apple Photos User Guide](https://support.apple.com/guide/photos/pht6e157c5f/mac)).
- **The free app:** it re-saves JPEG and HEIC at 95%, keeps PNG lossless and copies videos without re-encoding.
- **Preview:** Apple doesn't say.

### Can I remove metadata from many photos at once?

Yes. You can export a whole selection from Photos, point ExifTool at a folder (`exiftool -gps:all= -xmp:geotag= FOLDER`) or drag a batch onto Strip Metadata in the app.

### Is there a "share without location" switch on a Mac?

Apple doesn't document one. Its personal safety guide describes the share sheet's **Options > Location** switch for iPhone and iPad only ([Apple](https://support.apple.com/guide/personal-safety/ips0d7a5df82)). On a Mac, use the Photos Sharing setting from Method 2 or strip the file before you share it.

## Next steps

Strip metadata last, after you resize, compress or convert. That way, the copy you share is the clean one.

- [Resize images on a Mac](https://yummyorange.com/blog/resize-images-on-mac)
- [Compress files on a Mac](https://yummyorange.com/blog/compress-files-on-mac)
- [Convert any file on your Mac](https://yummyorange.com/blog/convert-files-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
