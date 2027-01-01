---
title: "Remove Background on Mac: 5 Free Background Removers"
description: "Remove a photo's background on a Mac for free with Finder, Preview, Photos or Keynote, for a transparent PNG or a white product background."
date: "2026-12-06"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/remove-background-from-image-on-mac"
slug: "remove-background-from-image-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A black, tan and white Cavalier King Charles spaniel in close-up in front of a green hedge, the kind of photo a Mac can cut out of its background."
tags: ["remove background", "background remover", "transparent PNG", "Mac", "product photos"]
lastUpdated: "2026-12-06"
---

Your Mac has a free background remover built in. In Finder, **Control-click the image and choose Quick Actions > Remove Background** ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/mchl97ff9142/mac)). A transparent PNG copy appears beside the original, and the original stays as it was ([MacRumors](https://www.macrumors.com/how-to/remove-background-from-image-macos)). It works on macOS Ventura 13 or later ([9to5Mac](https://9to5mac.com/2022/12/03/remove-backgrounds-from-images-on-mac/)).

Preview, Photos and Keynote can do it too. The steps below follow Apple's guides for macOS Golden Gate (27). If you used remove.bg, note that its standalone site shut down on December 1, 2026 ([AlternativeTo](https://alternativeto.net/news/2026/9/end-of-an-era-remove-bg-shuts-down-standalone-service-and-moves-to-the-canva-ecosystem/)).

> **Key Takeaways**
>
> - **Fastest:** in Finder, Control-click the image and choose Quick Actions > Remove Background. You get "[name] Background Removed.png" beside the original (macOS Ventura 13 or later).
> - **Image already open:** Preview's Remove Background converts the file to PNG, so duplicate it first if you want to keep the original.
> - **Cutout to paste:** Photos' Copy Subject puts the subject on the clipboard. In Preview, File > New from Clipboard turns it into a file.
> - **New background:** a free drag-and-drop app puts white, a colour, a gradient or a picture behind the subject (macOS Sonoma 14 or later).
> - **remove.bg is gone:** its standalone site closed on December 1, 2026 and now redirects to Canva.

## Which background remover should you use?

Finder is the fastest, and it keeps your original. Every built-in option arrived with macOS Ventura 13 in 2022, even where Apple's guides only list it in later versions.

<!-- UNIQUE INSIGHT: Finder's and Preview's Remove Background shipped with macOS Ventura 13 in late 2022 (9to5Mac, OSXDaily, MacMost), but Apple's Ventura and Sonoma guides don't list the Finder action, and the Preview guide only documents the button from Tahoe 26. -->

| Method | Best for | You get | Needs |
|---|---|---|---|
| Finder Quick Action | Speed, no app to open | A new transparent PNG beside the original | macOS Ventura 13 or later |
| Preview | The image you're editing | The same file, converted to PNG | macOS Ventura 13 or later |
| Photos: Copy Subject | Pasting a cutout into a message or document | The subject on the clipboard | macOS Ventura 13 or later |
| Keynote, Pages, Numbers | Slides and pages, edges fixed by hand | The cutout inside the document | iWork 12.2 or later on macOS Ventura 13 |
| Drag-and-drop app | A white, colour or picture background | A new JPG or PNG beside the original | macOS Sonoma 14 or later, Apple silicon |

## Method 1: Finder Quick Action (fastest)

Finder's Remove Background makes a cutout copy without opening any app. It has worked since macOS Ventura 13, even though Apple's Ventura and Sonoma guides don't list it ([9to5Mac](https://9to5mac.com/2022/12/03/remove-backgrounds-from-images-on-mac/), [OSXDaily](https://osxdaily.com/2023/01/19/how-to-remove-the-background-from-images-on-mac-with-a-quick-action/)).

1. Select the image in Finder.
2. Control-click (or right-click) it and choose **Quick Actions > Remove Background**.
3. Don't see it? Apple's guide for macOS Golden Gate (27) puts it under **More** ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/mchl97ff9142/mac)).

**Check:** a new file named "[name] Background Removed.png" appears in the same folder, and the original isn't changed ([MacRumors](https://www.macrumors.com/how-to/remove-background-from-image-macos), [OSXDaily](https://osxdaily.com/2023/01/19/how-to-remove-the-background-from-images-on-mac-with-a-quick-action/)). Apple's guide doesn't describe the output.

- **Missing from the menu?** Choose Quick Actions > Customize. Apple's Sequoia 15 guide says Extensions settings then opens, "where you can add extra Finder extensions, such as Remove Background" ([Apple, macOS Sequoia 15](https://support.apple.com/guide/mac-help/mchl97ff9142/15.0/mac/15.0)).
- **Need white, not see-through?** See "White backgrounds for product photos" below.

## Method 2: Preview (the image you have open)

Preview removes the background from the image you're viewing, in the file itself. MacMost found the option in the Tools menu on macOS Ventura 13 ([MacMost](https://macmost.com/macos-remove-background-tips-and-tricks.html)), and Apple's current guide shows a Remove Background button ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw15636/mac)).

1. Open the image in Preview.
2. Click **Remove Background**. If you can't see the button, look in the **Tools** menu.
3. If Preview asks to convert the document to PNG, click **Convert**. To keep the original as it is, click Cancel instead, choose **File > Duplicate** and remove the background in the copy.

**Check:** the background is gone and the file is now a PNG. To reverse it, choose **Edit > Undo**.

- **Why PNG:** as MacMost puts it, "it is going to convert to PNG because it needs that for transparency." JPG can't store see-through pixels.
- **Plain, one-colour background?** Preview's older Instant Alpha tool suits backgrounds that are "mainly the same color." Choose Markup toolbar > Instant Alpha, drag over the background, then press Delete ([Apple, macOS Sequoia 15](https://support.apple.com/guide/preview/prvw15636/11.0/mac/15.0)). Apple's guides for macOS Tahoe 26 and macOS Golden Gate (27) no longer mention it.

## Method 3: Photos Copy Subject (paste the cutout)

Photos can lift the subject off a photo and put it on the clipboard. The feature came with Photos on macOS Ventura 13 ([Apple Photos User Guide, Ventura](https://support.apple.com/guide/photos/pht53d914053/8.0/mac/13.0)).

1. Control-click the photo and choose **Copy Subject** ([Apple Photos User Guide](https://support.apple.com/guide/photos/pht53d914053/mac)).
2. Paste it where you need it, such as an email or a slide.
3. If you need a file, open Preview and choose **File > New from Clipboard** ([Apple Preview User Guide](https://support.apple.com/guide/preview/prvw1501/mac)).
4. Choose **File > Export**, set Format to PNG and click Save.

**Check:** the PNG opens showing only the subject.

- **Share Subject** sends "just the subject, with the background removed" (Apple).
- **Beyond Photos:** Apple's Ventura guide says you can use the feature in "Safari, Quick Look, Mail, and more."
- Copy Subject doesn't create a file on its own. Steps 3 and 4 turn the clipboard into one.

## Method 4: Keynote, Pages or Numbers (inside a document)

Apple's iWork apps remove a background right on the slide or page, and you can fix the edges by hand. The option arrived in iWork 12.2 on October 25, 2022, and the release notes said it "Requires macOS 13" ([9to5Mac](https://9to5mac.com/2022/10/25/iwork-update-ipados-16-facetime-imessage/)).

1. Select the image.
2. In the Format sidebar, click the **Image** tab, then **Remove Background** ([Apple Keynote User Guide](https://support.apple.com/guide/keynote/tan811faceea/mac), [Apple Pages User Guide](https://support.apple.com/guide/pages/tan0fbbd8428/mac)).
3. Refine the result:
   - Drag over a colour to remove more of it.
   - Option-drag to remove that colour everywhere in the image.
   - Shift-drag to add colour back.
4. Click **Done**, or click **Reset** to undo the removal.

**Check:** the subject sits on your slide or page with no background around it.

- Apple's only promise is "If possible, the background is automatically removed."
- The cutout stays inside the document. Apple's guides don't describe saving it as a separate image, so use Finder or Preview when you need a file.

## Method 5: Put a new background behind the subject

Sometimes you want a new background rather than none: white for a shop listing, or a colour or gradient for a profile picture. In YummyOrange, a free, open-source (MIT) Mac app, you drag the photo, press ⌘ Command and let go on Add Background…. Disclosure: we make it. The app needs macOS Ventura 13 or later on an Apple silicon Mac and takes about 7 MB. Cutting out the subject needs macOS Sonoma 14 or later, because the app uses the Mac's own subject lifting.

1. Start dragging the photo and press **⌘ Command**.
2. Let go on **Add Background…**. A window opens with a live preview.
3. Tick **Remove photo's own background**.
4. Pick what goes behind the subject: a colour (White is first), one of six gradients, a Mac wallpaper or any picture.
5. Optional: set Padding, Corners, Shadow and a Ratio (Auto, 1:1, 4:5, 9:16 or 16:9).
6. Click **Save** or press Return.

**Check:** a new file, "*name* background", appears beside the original in the photo's own format (for example, "*name* background.jpg"). The original is kept.

![The Add Background window in YummyOrange shows the spaniel cut out of its garden and placed on the Sunset gradient at 4:5, with Remove photo's own background ticked and the colour swatches and the Padding, Corners and Shadow sliders beside it.](app-still.webp)

*The spaniel lifted off its garden background and placed on the Sunset gradient at 4:5.*

- **Transparent PNG:** choose the colour-picker swatch and drag its opacity to 0. The app then saves "*name* background.png", because JPG can't hold transparency.
- **One photo per window.** It works on single pictures, not on every frame of an animated GIF.
- **On macOS Ventura 13,** the app explains that it can't remove the background.
- Everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read its source on GitHub](https://github.com/furqan4545/yummyorange).

## Fix a bad cutout

Apple's tools guess where the subject ends, and Apple promises only "If possible." MacMost's tests found that "Sometimes it may grab some extra pixels. Sometimes it may leave out part of the subject" ([MacMost](https://macmost.com/macos-remove-background-tips-and-tricks.html)).

- **Extra pixels or missing parts:** redo the cutout in Keynote or Pages. There you can drag to remove more and Shift-drag to add parts back.
- **Two subjects when you wanted one:** in MacMost's example, the tool kept both giraffes. Crop the photo to the subject you want first, then remove the background.
- **Plain studio backdrop:** in Keynote, Option-drag over the backdrop to remove that colour everywhere. Preview's Instant Alpha also suits one-colour backgrounds, according to Apple's guides up to macOS Sequoia 15.
- **Preview overwrote your original:** choose Edit > Undo. Next time, choose File > Duplicate first.
- **No Remove Background in Finder:** choose Quick Actions > Customize and add it in Extensions settings.

## White backgrounds for product photos

Shops want a white background, not a transparent one. Amazon asks for pure white on the main image, and Google recommends a clean white or light neutral background.

- **Amazon main image:** "MAIN images must have a pure white background," meaning "RGB color values of 255, 255, 255," according to an Amazon staff post on the Seller Forums from about 2021 ([Amazon Seller Forums](https://sellercentral.amazon.com/seller-forums/discussions/t/86af5299720a1cd2cb752c2e3b4f88bd)). Check Seller Central's current image rules before you list.
- **Google Merchant Center:** a "hero shot" on a "clean, solid white or light neutral background," at "1500 x 1500 pixels or larger," with the product filling "75% to 90% of the frame" ([Google Merchant Center Help](https://support.google.com/merchants/answer/18353357?hl=en)).
- **Why it matters:** in Baymard Institute's usability testing, "56% of users' first actions were to immediately begin exploring product images" on a product page ([Baymard Institute](https://baymard.com/blog/ensure-sufficient-image-resolution-and-zoom), 2020).

Here's how to make one:

- **With the free app:** tick Remove photo's own background, pick **White**, set Ratio to **1:1**, and use Padding to set how much of the frame the product fills.
- **With built-in tools:** in Keynote, place the photo on a white slide, remove its background, then choose **File > Export To > Images** ([Apple Keynote User Guide](https://support.apple.com/guide/keynote/tana0d19882a/mac)).
- **Size:** need 1500 x 1500 px? [Resize images on a Mac](https://yummyorange.com/blog/resize-images-on-mac).
- **Before uploading:** [remove location data](https://yummyorange.com/blog/remove-metadata-on-mac) from product photos you took at home.

## What happened to remove.bg?

remove.bg's standalone website shut down on December 1, 2026. AlternativeTo quotes the announcement: "We're migrating remove.bg's background removal functionality into the Canva platform" ([AlternativeTo](https://alternativeto.net/news/2026/9/end-of-an-era-remove-bg-shuts-down-standalone-service-and-moves-to-the-canva-ecosystem/)). When we checked on December 6, 2026, remove.bg and its pricing page both redirected to Canva.

<!-- UNIQUE INSIGHT: On 2026-12-06 the top-ranking "remove background mac" guides checked in research (Setapp, CleanMyMac, Make Tech Easier, MacRumors) did not mention the remove.bg shutdown, and two still walked readers through it. -->

Free online alternatives now come with limits:

- **Adobe Firefly:** free with an Adobe account through "free daily generations," and Adobe doesn't say how many. It accepts JPEG, PNG or WEBP files up to 50MB and downloads a transparent PNG. Unlimited use needs a paid Firefly plan ([Adobe](https://www.adobe.com/products/firefly/features/remove-background.html)). Adobe Express's background remover address now opens this Firefly page.
- **Adobe Express:** some free users report that the background remover moved behind Premium. On November 17, 2026, Adobe staff said some customers may see "features that require a Premium subscription" as part of tests that are "not necessarily permanent" ([Adobe Community](https://community.adobe.com/questions-329/the-background-remover-has-been-made-premium-on-the-free-version-of-adobe-express-which-means-i-have-to-start-paying-for-it-why-1654401)).
- **Canva:** Canva's help pages say the background remover comes with paid plans, and that transparent-background downloads need a paid plan such as Pro ([Canva Help](https://www.canva.com/help/background-remover/), [Canva Help](https://www.canva.com/help/transparent-background/)). Its features page mentions "a limited number of free high-resolution downloads" for free users. Because Canva's pages disagree, check the current terms before you rely on it.

![Edvard Munch's The Scream, a figure on a bridge holding its face in its hands, captioned 'When the free background remover' above and 'wants a paid plan for the transparent PNG' below.](meme-scream-paid-png.jpg)

*Base image: [“The Scream”](https://commons.wikimedia.org/wiki/File:Edvard_Munch,_1893,_The_Scream,_oil,_tempera_and_pastel_on_cardboard,_91_x_73_cm,_National_Gallery_of_Norway.jpg) by Edvard Munch, 1893, public domain, via Wikimedia Commons; caption added.*

The built-in Mac tools need no account and have no daily allowance.

## FAQ

### Is there a free background remover on Mac?

Yes. Finder, Preview, Photos, Keynote, Pages and Numbers all remove backgrounds for free on macOS Ventura 13 or later. To put a new background behind the subject, use the drag-and-drop app in Method 5. It's free and open source (MIT) and needs macOS Sonoma 14 or later on Apple silicon.

### How do I make a background transparent on a Mac?

Use Finder's Remove Background, which saves a transparent PNG beside the original. Preview does the same to the open file. In the drag-and-drop app, set the colour picker's opacity to 0 to get a transparent PNG.

### Why did my JPG turn into a PNG?

PNG can store transparency and JPG can't, so Preview converts the file when it removes the background ([MacMost](https://macmost.com/macos-remove-background-tips-and-tricks.html)). Choose Edit > Undo to go back, and use File > Duplicate first next time.

### Can I remove a background on macOS Monterey or older?

Not with Apple's automatic tools, which arrived with macOS Ventura 13. Before then, Preview and Keynote offered Instant Alpha, which works on backgrounds that are mainly one colour.

### Does remove.bg still work?

Not as its own site. remove.bg's standalone site closed on December 1, 2026, and its address now redirects to Canva's background remover.

## The bottom line

Finder's Remove Background handles most jobs in two clicks and keeps your original. Use Preview for the file you're editing, Copy Subject when you want to paste a cutout, and a new white background when a shop listing needs one.

Related guides:

- [Resize images on a Mac](https://yummyorange.com/blog/resize-images-on-mac)
- [Convert HEIC to JPG on a Mac](https://yummyorange.com/blog/heic-to-jpg-on-mac)
- [Make a photo collage on a Mac](https://yummyorange.com/blog/make-photo-collage-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).