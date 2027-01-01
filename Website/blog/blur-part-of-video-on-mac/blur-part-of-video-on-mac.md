---
title: "How to Blur Part of a Video on a Mac: 5 Ways (4 Free)"
description: "Blur part of a video on a Mac: free ways to cover a face, name or plate, tools that track a moving face, and why passwords need a black box instead."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/blur-part-of-video-on-mac"
slug: "blur-part-of-video-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An audio mixer beside a silver MacBook keyboard on a dark desk."
tags: ["blur video", "Mac", "video editing", "privacy", "iMovie", "Final Cut Pro"]
lastUpdated: "2026-12-05"
---

Your Mac can't blur part of a video out of the box. QuickTime Player only trims, splits, rearranges and rotates ([Apple](https://support.apple.com/guide/quicktime-player/qtpf2115f6fd/mac)). Photos can't either: "You can't retouch a video using the Photos editing tools," says [Apple](https://support.apple.com/guide/photos/pht5c38b77c5/mac). And iMovie has no blur effect.

So pick a tool by one question: does the thing you're hiding move?

Want it gone instead of blurred? [Crop the video](https://yummyorange.com/blog/crop-video-on-mac) or [trim that part out](https://yummyorange.com/blog/trim-video-on-mac).

> **Key Takeaways**
>
> - **Stays put** (a name, number plate, corner of the screen): a fixed box covers it, free (Methods 1 and 2).
> - **Moves** (a face walking past): you need tracking. DaVinci Resolve does it free. Final Cut Pro and YouTube Studio track too.
> - **Secrets get a solid black box:** passwords, keys, names, numbers. Software has recognized blurred faces and rebuilt pixelated text.
> - **Before you share,** scrub the export frame by frame and keep the unblurred original private.

## Which tool should you use?

<!-- UNIQUE INSIGHT: A tool-by-job chooser split by whether the target moves. None of the five ranking pages has one; each cell traces to Apple, Blackmagic, YouTube Help or the app's product facts. -->

| Tool | Cost | Follows a moving face? | Best for |
|---|---|---|---|
| 1. Free drag-and-drop app | Free | No: use one box per stretch | Blur, pixelate or black boxes, fast |
| 2. iMovie | Free | By hand, with keyframes | A black box over one spot |
| 3. DaVinci Resolve | Free (Resolve Studio: $295) | Yes | Moving faces, at no cost |
| 4. Final Cut Pro | $299.99, or $12.99/month in Creator Studio | Yes | Moving faces, if you have it |
| 5. YouTube Studio | Free, in the browser | Yes | Videos you post on YouTube |

## Method 1: Blur, pixelate or black out boxes with a free app

YummyOrange is a free, open-source (MIT) Mac app that covers parts of a video with boxes. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Start dragging the video. Press **⌘ Command**, then let go on **Redact…** in the wheel that opens.
2. Drag a box over the face, name or number plate.
3. Under **Style**, choose **Blur**, **Pixelate** or **Black**.
4. The box covers the whole clip. Need only part of it? Press **I** and **O** to set where the box starts and ends.
5. Click **Save**.

![The Redact window for a sample video: one box blurs the bottom-left corner of the picture, with Style set to Blur and the box timed for the whole clip.](app-still.webp)

**Check:** saving *workshop.mp4* puts *workshop redacted.mp4* beside the original.

- **No tracking.** For a moving face, add several boxes, each for its own stretch, or draw one big box.
- **Up to 64 boxes per save,** each with its own style, place and time. Need more? Save, then redact the copy.
- **Pixelate** turns whatever fills the box into at most eight blocks across. **Black** leaves nothing to see.
- **Quality:** the picture is re-encoded (H.264 for MP4, MOV and MKV; VP9 for WebM), so it loses a little. Sound is copied as it is.
- Works on photos too, with **Find Faces** and **Find Text**.
- Everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the code on GitHub](https://github.com/furqan4545/yummyorange).

## Method 2: Cover the spot in iMovie

iMovie is free, and the current version needs macOS 26.6 or later ([Mac App Store](https://apps.apple.com/us/app/imovie/id408981434?mt=12)). It has no blur effect ([MacMost](https://macmost.com/?p=32329)), but it can lay a black box or a pre-blurred image over your clip as a picture-in-picture overlay ([Apple](https://support.apple.com/guide/imovie/mova1aaa682b/mac)).

1. Get a cover: a plain black image, or a blurred still of the spot.
2. Drag it into the timeline above the clip, and drag its ends so it lasts as long as the spot is on screen.
3. Click **Video Overlay Settings** and choose **Picture in Picture**.
4. In the viewer, drag and resize the inset over the spot.
5. Spot moves? Click **Add Keyframe**, move the playhead and drag the inset again. Repeat, then click **Apply**.

**Check:** play it back. The box should sit on the spot the whole time.

- No real tracking: every keyframe is placed by hand.
- Users on Apple's forum report one overlay at a time. For a second spot, export, re-import and repeat ([Apple Community](https://discussions.apple.com/thread/252367079)).

## Method 3: Track a face for free in DaVinci Resolve

DaVinci Resolve 21 is free on Mac. The paid Resolve Studio ($295) adds Magic Mask and AI region tracking ([Blackmagic Design](https://www.blackmagicdesign.com/products/davinciresolve)). The free version can still track a window you draw and blur inside it, as [tryuncle's guide, updated for Resolve 21](https://tryuncle.com/learn/davinci-resolve/how-to-blur-a-face-in-davinci-resolve), shows:

1. Open the clip on the **Color** page.
2. Draw a window around the face.
3. Track the window so it follows the face.
4. Add a blur inside the window.

**Check:** play it back. The blur should stay on the face.

These steps come from a third-party guide, not Blackmagic's own docs.

## Method 4: Track a face in Final Cut Pro

Final Cut Pro follows a moving face for you. It costs $299.99 once, or comes with Apple Creator Studio for $12.99 a month or $129 a year, and needs macOS 15.6 or later with 8 GB of RAM ([Apple](https://www.apple.com/final-cut-pro/)). Apple's trial page offers 30 days of Creator Studio free ([Apple](https://www.apple.com/final-cut-pro/trial/)).

1. Choose **Final Cut Pro > Settings > General**, and set **Drop Effect in Viewer** to **Add Tracker**.
2. In the Effects browser, find **Censor** (or **Gaussian Blur**).
3. Drag it onto the face in the viewer.
4. Click **Analyze**.

Steps from Apple's guides to [tracking an effect](https://support.apple.com/guide/final-cut-pro/ver02684fa6a/mac) and [adjusting effects](https://support.apple.com/guide/final-cut-pro/ver4e3296f/mac).

**Check:** play it back. The blur moves with the face.

- The tracker needs a face that's in focus with high contrast. A busy background can confuse it ([Apple](https://support.apple.com/guide/final-cut-pro/ver02684fa6a/mac)).
- Prefer to watch? [MacMost walks through it in a short video](https://macmost.com/how-to-blur-or-pixelate-a-moving-face-or-object-in-final-cut-pro.html) (July 2026).

## Method 5: Blur it in YouTube Studio

<!-- UNIQUE INSIGHT: None of the five ranking pages covers YouTube Studio's free Track object blur, a no-cost tracking option for videos headed to YouTube. -->

Posting on YouTube anyway? YouTube Studio blurs faces and custom areas for free in the browser, and it can track them ([YouTube Help](https://support.google.com/youtube/answer/9057652?hl=en)). It only helps with videos that end up on YouTube.

1. In YouTube Studio, click **Content** and pick the video.
2. Click **Editor**, then **Blur**.
3. Choose **Face blur**, or **Custom blur** for anything else.
4. For a custom blur, set the shape (**Rectangle** or **Oval**), then choose **Track object** or **Fix blur position**.
5. Save your edit.

**Check:** watch the edited video. The blur should follow the face or stay where you put it.

- **No undo.** Since June 2025, saved edits can't be reverted. Keep your original file.
- **Popular videos.** On a video with over 100,000 views, you may not be able to save edits. Face blur and channels in the YouTube Partner Program are exceptions.

## Also free: Shotcut

Shotcut is a free, open-source editor. To blur part of a clip, stack three filters in this order: **Mask: Simple Shape**, a **Blur** filter, then **Mask: Apply** ([Shotcut 18.12 release notes](https://shotcut.org/blog/new-release-181223/), [Shotcut forum](https://forum.shotcut.org/t/how-to-blur-2-objects-or-more/10896)).

## Blur, pixelate or black box?

Blur suits bystanders and background clutter. For anything that must stay secret, such as a password, API key, name, number or a face nobody may identify, use a solid black box. Software has beaten both blur and pixelation:

- **Faces:** in a 2016 study, a neural network still recognized faces in pixelated and blurred images, including YouTube-style blur ([McPherson, Shokri and Shmatikov, arXiv](https://arxiv.org/abs/1609.00408)).
- **Text:** Bishop Fox's Unredacter tool rebuilds pixelated text. The security firm says to "never, ever, ever use pixelation as a redaction technique" ([Bishop Fox](https://bishopfox.com/tools/unredacter)).

Blur still has its place. The UK's privacy regulator, the ICO, lists "blurring, masking, or using a solid fill" as acceptable ways for organizations to hide other people in footage ([ICO video surveillance guidance](https://cy.ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/cctv-and-video-surveillance/guidance-on-video-surveillance-including-cctv/governance-post-deployment/), last updated January 2024 and marked under review).

![The same made-up password hidden three ways: blurred, pixelated, and covered by a solid black box that leaves nothing to read.](blur-pixelate-blackbox.png)

*Our own illustration, with a made-up password.*

## Check before you share

![Meme of a fluffy grey cat curled up with a paw over its face, captioned: Me watching my screen recording back. My password at 0:42.](meme-cat-password.jpg)

*Base photo: [“Chinchilla cat (3456650534)”](https://commons.wikimedia.org/wiki/File:Chinchilla_cat_(3456650534).jpg) by allen watkin from London, UK, [CC BY-SA 2.0](https://creativecommons.org/licenses/by-sa/2.0), via Wikimedia Commons; caption added; shared under the same licence.*

Our own checklist:

- **Cover every frame** the item appears in, not just most of them.
- **Scrub the export** frame by frame before you post it.
- **Delete the unblurred original,** or keep it somewhere private.
- **Listen too.** Someone says a name aloud? [Bleep out the word](https://yummyorange.com/blog/bleep-out-words-in-video-on-mac).
- **Strip hidden data.** Files can carry location details, so [remove location and metadata](https://yummyorange.com/blog/remove-metadata-on-mac) before sharing.

## FAQ

### Can Photos hide a face in a video?

<!-- UNIQUE INSIGHT: Photos Clean Up pixelates faces in stills only, a limit none of the five ranking pages states. -->

No. Photos' Clean Up can pixelate a face you brush over, but only in photos ([Apple](https://support.apple.com/guide/photos/pht5c38b77c5/mac)), and it needs an M1 or later Mac with macOS 15.1 or later ([Apple](https://support.apple.com/121429)). For video, Photos offers trim, filters, crop and adjust ([Apple](https://support.apple.com/guide/photos/phte8a1fcd79/mac)).

### How do I blur part of a screen recording?

A recording made with Shift-Command-5 is saved as a .mov file ([Apple](https://support.apple.com/guide/mac-help/mh26782/mac)), so blur it like any other video with the methods above. If a password, email or key shows on screen, use a black box, not blur. Recording too big to send? [Shrink the screen recording](https://yummyorange.com/blog/reduce-screen-recording-size-on-mac).

## The bottom line

A blur protects only what it covers, in every frame. Watch your export once, start to finish, before anyone else sees it.

More video guides:

- [Remove the sound from a video](https://yummyorange.com/blog/remove-audio-from-video-on-mac)
- [Convert MOV to MP4](https://yummyorange.com/blog/mov-to-mp4-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
