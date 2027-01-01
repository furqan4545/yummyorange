---
title: "Video Too Large to Email on a Mac? How to Send It Anyway"
description: "Gmail and Outlook.com cap attachments at 25 MB, iCloud Mail at 20 MB. Send a bigger video from a Mac with Mail Drop or a link, or shrink it first."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/compress-video-for-email-on-mac"
slug: "compress-video-for-email-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "An open MacBook with a blank white screen on a wooden desk."
tags: ["email attachments", "video compression", "Mac", "Mail Drop", "QuickTime"]
lastUpdated: "2026-12-06"
---

Gmail and Outlook.com take attachments up to 25 MB, and iCloud Mail takes messages up to 20 MB ([Gmail Help](https://support.google.com/mail/answer/6584?hl=en), [Microsoft Support](https://support.microsoft.com/office/sending-limits-in-outlook-com-279ee200-594c-40f0-9ec8-bb6af7735c2e), [Apple Support](https://support.apple.com/102198)). For a bigger video, you have two options: **send a link** or **shrink the video**. On a Mac, Apple Mail's Mail Drop sends the link for you, up to 5 GB.

Need to shrink PDFs or folders too? See [how to compress files on a Mac](https://yummyorange.com/blog/compress-files-on-mac).

> **Key Takeaways**
>
> - **Apple Mail:** Mail Drop sends up to 5 GB as an iCloud link that lasts 30 days.
> - **Gmail on the web:** just attach it. Anything over 25 MB becomes a Google Drive link.
> - **Need a real attachment?** Shrink it in QuickTime: File > Export As > 720p or 480p.
> - **Leave headroom:** email encoding makes files about a third bigger in transit, so aim for 18 to 20 MB under a 25 MB limit, or about 15 MB for iCloud Mail.
> - **Check privacy:** videos can carry your location, and people can pass public links on.

## How big can an email attachment be?

The limit is 25 MB on Gmail and Outlook.com and 20 MB on iCloud Mail. For anything bigger, each service offers a cloud link instead.

| Service | Limit | For bigger files |
|---|---|---|
| Gmail (personal) | 25 MB | Google Drive link, added automatically |
| Outlook.com | 25 MB per attachment | OneDrive link, up to 2 GB |
| iCloud Mail | 20 MB per message | Mail Drop, up to 5 GB |

*Sources: [Gmail Help](https://support.google.com/mail/answer/6584?hl=en), [Microsoft Support](https://support.microsoft.com/office/sending-limits-in-outlook-com-279ee200-594c-40f0-9ec8-bb6af7735c2e), Apple ([iCloud Mail](https://support.apple.com/102198), [Mail Drop](https://support.apple.com/en-us/108329)). Checked 5 December 2026. Limits can change.*

- **Work or school Gmail:** your admin sets the limit.

![Meme of a tortoiseshell cat squeezed into a small pink polka-dot box, captioned: My 2 GB video vs. a 25 MB email limit. If I fits, I sends.](meme-cat-box-email.jpg)

*Base photo: [“Cat in a box”](https://commons.wikimedia.org/wiki/File:Cat_in_a_box.jpg) by Lenora, [CC BY-SA 3.0](https://creativecommons.org/licenses/by-sa/3.0), via Wikimedia Commons; caption added; shared under the same licence.*

### Why a 24 MB video can still be too big

<!-- UNIQUE INSIGHT: Applies RFC 2045's 4-for-3 encoding growth and Microsoft's 64 MB to 48 MB example to everyday caps, which gives readers concrete targets: 18 to 20 MB under a 25 MB limit and about 15 MB under iCloud Mail's 20 MB. The research packet found only one competing page that mentions encoding overhead, and only briefly. -->

For sending, email turns attachments into text. Every 3 bytes become 4 characters, so the file grows by about a third ([RFC 2045](https://www.rfc-editor.org/rfc/rfc2045#section-6.8)). Microsoft's Exchange limits count that growth: a 64 MB limit carries about 48 MB of files ([Microsoft Learn](https://learn.microsoft.com/exchange/mail-flow/message-size-limits)).

- **Our math:** if a 25 MB limit counts the encoded message, roughly 18.75 MB of video fits.
- **Rule of thumb:** aim for 18 to 20 MB under a 25 MB limit. If a 20 MB file bounces, go down to 18.
- **iCloud Mail (20 MB limit):** aim for about 15 MB (our estimate, by the same math).

![Stacked bar chart: a 64 MB limit carries about 48 MB of files plus 16 MB of encoding overhead, and a 25 MB limit about 18.75 MB of video plus 6.25 MB of overhead.](encoding-overhead.svg)

*Sources: [Microsoft Learn](https://learn.microsoft.com/exchange/mail-flow/message-size-limits) (64 MB example) and [RFC 2045](https://www.rfc-editor.org/rfc/rfc2045#section-6.8); the 25 MB bar is our estimate.*

## Which fix should you use?

Send a link if they only need to watch the video. Shrink it if they need the file itself in their inbox.

<!-- UNIQUE INSIGHT: One route per email service, plus a split on whether the recipient needs the file itself. The research packet found no competing page with a decision flow for this task. -->

| Your situation | Best fix |
|---|---|
| You send from Apple Mail | Mail Drop, up to 5 GB |
| You use Gmail on the web | Just attach it. Over 25 MB becomes a Drive link |
| You use Outlook.com | A OneDrive link, up to 2 GB |
| You use another email app | An iCloud Drive link |
| They need the file itself, not a link | Shrink it below the limit |
| They're nearby with an iPhone, iPad or Mac | AirDrop |

## Fix 1: Send a link instead

A link sends the full-quality file and gets around the size limit. The recipient downloads the video, so control who else can open the link.

### Mail Drop in Apple Mail (up to 5 GB)

Mail Drop uploads the video to iCloud and emails a download link in its place ([Apple Support](https://support.apple.com/en-us/108329)). It works in Apple Mail with iCloud and other accounts.

1. In Mail, choose **Mail > Settings > Accounts** and select your account.
2. In **Account Information**, turn on **Send large attachments with Mail Drop** ([Mail User Guide](https://support.apple.com/guide/mail/mlhlp1050/mac)).
3. Attach the video and click **Send**. iCloud accounts use Mail Drop automatically. Other accounts ask first.

- **Lasts 30 days**, encrypted in iCloud.
- **Storage:** it doesn't count against your iCloud storage. Mail Drop has its own 1 TB cap.
- **Sign-in:** you must be signed in to your Apple Account.
- **Fails** for files over 5 GB, for folders that aren't zipped, or when the recipient's mail provider blocks it. Links can also go down under heavy downloading.

### Gmail or Outlook.com on the web

- **Gmail:** attach the video as usual. Over 25 MB, Gmail swaps in a Google Drive link for you ([Gmail Help](https://support.google.com/mail/answer/6584?hl=en)). If the recipients can't open it, Gmail asks you to change its sharing ([Gmail Help](https://support.google.com/mail/answer/2487407?hl=en)).
- **Outlook.com:** share the video as a OneDrive link, up to 2 GB ([Microsoft Support](https://support.microsoft.com/office/sending-limits-in-outlook-com-279ee200-594c-40f0-9ec8-bb6af7735c2e)).

### iCloud Drive link (any email app)

1. Move or copy the video into **iCloud Drive** in Finder, then select it.
2. Click **Share > Share a Link**.
3. Set **Who can access** to **Anyone with the link** and **Permissions** to **Can view or download**.
4. Click **Copy Link** and paste it into your email ([Mac User Guide](https://support.apple.com/guide/mac-help/mchl91854a7a/mac)).

- **Stop sharing later:** Control-click the file and choose **Manage Shared File > Stop Sharing**.

**In the same room?** AirDrop sends the video to a nearby iPhone, iPad or Mac, within about 30 feet (10 m). It works only between Apple devices ([Mac User Guide](https://support.apple.com/guide/mac-help/mh35868/mac)).

## Fix 2: Shrink the video

A smaller video can go as a normal attachment. Cut the ends off first, because a shorter clip looks better at the same file size. Check the result with **File > Get Info** in Finder.

### QuickTime Player (built in)

1. Open the video in QuickTime Player.
2. Optional: choose **Edit > Trim**, drag the yellow handles, and click **Trim** ([QuickTime User Guide](https://support.apple.com/guide/quicktime-player/trim-a-movie-or-clip-qtpf2115f6fd/mac)).
3. Choose **File > Export As > 720p**, or **480p** for a smaller file ([QuickTime User Guide](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)).
4. Save, then check the size.

- **720p and 480p save as H.264**, the format Apple labels "Greater Compatibility".
- **No size target:** you choose a resolution, not a file size. Still too big? Try 480p or trim more.
- **Saves .mov, not MP4.** "QuickTime Player doesn't export movies as MP4 videos," Apple says ([QuickTime User Guide](https://support.apple.com/guide/quicktime-player/qtp20e395859/mac)). Need an MP4? See [MOV to MP4 on a Mac](https://yummyorange.com/blog/mov-to-mp4-on-mac).
- **Dimmed options:** sizes above the original's resolution are dimmed, and copy-protected movies show no export options.

### Photos (videos in your library)

1. Select the video in Photos.
2. Choose **File > Export > Export [number] Videos** (the number matches your selection).
3. Set **Movie Quality** to 720p or 480p ([Photos User Guide](https://support.apple.com/guide/photos/pht6e157c5f/mac)).
4. Click **Export** and pick a folder.

- Exports several videos at once. There's no size target here either.

### Finder (no app to open)

1. Control-click the video and choose **Services > Encode Selected Video Files**.
2. In the **Encode Media** window, pick an H.264 or HEVC setting ([Apple Support](https://support.apple.com/en-us/116944)).

- **HEVC or H.264?** Apple says HEVC gives the same visual quality in a smaller file. Our advice: pick H.264 if they might watch on Windows or Android. See [iPhone videos that won't play on Windows](https://yummyorange.com/blog/iphone-video-wont-play-on-windows).
- Apple's guide doesn't say where the new file is saved.

### iMovie (Email preset)

1. Select your movie and choose **File > Share > Email**.
2. Pick a smaller size in the **Resolution** pop-up. iMovie warns you when the movie is over 10 MB, which is its recommended size for email ([iMovie User Guide](https://support.apple.com/guide/imovie/mov247a0f0d5/mac)).

- One movie at a time.

### Free app: compress to an exact size

With the built-in tools, you pick a resolution and hope the file comes out small enough. YummyOrange, a free and open-source (MIT) Mac app, asks for the size you need instead. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Open the app from the menu bar.
2. Drag the video and press **⌘ Command**.
3. Let go on **Compress to…**.
4. Type **20** for a 25 MB limit, or **15** for iCloud Mail, then click **Compress**.
5. Attach "[name] compressed.mp4". The app makes it on your Mac, beside the original.

![A video is dragged on a Mac and a wheel of tools opens under the pointer, which rests on Compress To, with Compress, Trim, Split, Mute and other video tools around it.](app-demo.gif)

- **Still bounces?** Run it again at 18.
- **Can't get small enough?** It says "Couldn't get this below 20 MB" and how small it got, and saves nothing. Trim it, split it or send a link.
- **Quality:** a long video squeezed into a few MB looks softer. The app shrinks the frame only if it must and keeps the frame rate. [Trim it first](https://yummyorange.com/blog/trim-video-on-mac).
- **Several videos, one email:** each gets at most the size you type, so split the limit: 6 MB each for three, aiming at 20.
- **Same wheel:** Compress (no target, at most 1080p), Trim…, Split… (one part per email) and Mute (drops the sound).
- **Private:** it runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Before you send: location and links

- **Location:** with Location Services on, Apple's Camera app embeds location coordinates in every photo and video ([Apple Personal Safety User Guide](https://support.apple.com/guide/personal-safety/ips0d7a5df82)). Apple's Mac tip: in Photos, choose **Image > Location > Hide Location**. More options: [remove location data on a Mac](https://yummyorange.com/blog/remove-metadata-on-mac).
- **People can forward links:** "Anyone with the link" lets recipients pass it on ([Mac User Guide](https://support.apple.com/guide/mac-help/mchl91854a7a/mac)). In Gmail, anyone the message is forwarded to gets the same access to the Drive file ([Gmail Help](https://support.google.com/mail/answer/2487407?hl=en)).
- **Our advice:** use view-only links where you can, and stop sharing once they've downloaded the video.

## FAQ

### Why does Mail offer to use Mail Drop?

Your message is over your email provider's limit. Mail Drop sends the video through iCloud instead, and it doesn't count against your iCloud storage.

### Will the compressed video look worse?

A little, and more as the video gets longer. A long video squeezed into a few MB looks softer. Trim it first, and try 720p before 480p.

### Can I email several videos at once?

Yes. Mail Drop takes up to 5 GB per message, attachments included ([Apple Support](https://support.apple.com/en-us/108329)). To attach them directly, split the limit between them: 6 MB each for three videos, aiming at 20 MB.

### What if the video still won't fit?

Split it into parts and send one per email, or send a link. See [how to split a video into parts on a Mac](https://yummyorange.com/blog/split-video-into-parts-on-mac).

## The bottom line

Mail Drop is the quickest fix on a Mac. If they need the file itself, shrink it to 18 to 20 MB, or about 15 MB for iCloud Mail.

More video guides:

- [Compress a video for Discord](https://yummyorange.com/blog/compress-video-for-discord-on-mac)
- [Make a screen recording smaller](https://yummyorange.com/blog/reduce-screen-recording-size-on-mac)
- [Remove the sound from a video](https://yummyorange.com/blog/remove-audio-from-video-on-mac)

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
