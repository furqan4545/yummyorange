---
title: "How to Bleep Out Words in a Video on a Mac: 5 Ways"
description: "Bleep out words in a video on a Mac: silence each word and cover it with a 1 kHz tone using iMovie, Final Cut Pro, Premiere or a free drag-and-drop app."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/bleep-out-words-in-video-on-mac"
slug: "bleep-out-words-in-video-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A MacBook Pro on a desk next to a Blue Yeti USB microphone and a pair of headphones, set up for recording and editing spoken audio."
tags: ["bleep out words", "censor video", "Mac", "iMovie", "Final Cut Pro", "video editing"]
lastUpdated: "2026-12-05"
---

To bleep out a word in a video on a Mac, silence the word, then lay a short 1 kHz tone over the gap. That tone is the classic censor bleep. It was borrowed from the test tone engineers used to check their equipment ([The Conversation](https://theconversation.com/jerry-springer-and-the-history-of-that-bleeping-bleep-sound-204669), 2023).

iMovie does this for free. Final Cut Pro can also find the words for you. Want all the sound gone instead? See [how to remove the sound from a video](https://yummyorange.com/blog/remove-audio-from-video-on-mac).

> **Key Takeaways**
>
> - **The recipe:** silence the word, then cover the gap with a short 1 kHz tone.
> - **Free:** iMovie silences words (macOS 26.6 or later) but can't make a tone. Make one in Audacity.
> - **Finding words:** Final Cut Pro's Transcript Search finds spoken words on Apple silicon Macs. Premiere bleeps every word on a list you type.
> - **You pick the words.** None of these tools decides what counts as a swear.
> - **YouTube:** bleeped swearing can still earn ads. A strong swear in the title or thumbnail can't.

## Which tool should you use?

iMovie is the free pick. Final Cut Pro finds the words for you, and Premiere bleeps every word on a list you type.

<!-- UNIQUE INSIGHT: One table of the Mac bleeping tools with current versions, prices and macOS requirements, built from Apple's App Store listing (Nov 18, 2026), the Final Cut Pro specs and release notes, Adobe's censor tutorial and the product facts. The research found no ranking page with this comparison. -->

| Tool | Cost | Finds the word? | Makes the tone? | Catch |
|---|---|---|---|---|
| iMovie 10.4.6 | Free | No | No | Needs macOS 26.6 or later |
| Drag-and-drop app (Method 2) | Free | No, you mark it | Yes, or silence | macOS 13 or later, Apple silicon |
| Final Cut Pro 13.0 | $299.99, or $12.99/mo with Apple Creator Studio | Yes, Transcript Search | Yes, Test Oscillator | Search needs Apple silicon |
| Premiere Pro | Paid | Yes, from your word list | Yes, Bleep effect | You type every word to catch |
| Online tools | Free plans with limits | Varies | Varies | Your video may leave your Mac |
| QuickTime Player | Free, built in | No | No | Can only remove all the sound |

![Meme of the three wise monkeys carving at Nikko Toshogu shrine, captioned: When grandma wants to watch the vacation video. See no evil. Hear no evil. Bleep.](meme-monkeys-bleep.jpg)

*Base photo: [“Three Wise Monkeys of Nikko Toshogu - May 23, 2017”](https://commons.wikimedia.org/wiki/File:Three_Wise_Monkeys_of_Nikko_Toshogu_-_May_23,_2017.jpg) by foooomio, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons; caption added.*

## Method 1: iMovie (free)

iMovie is free from Apple. Version 10.4.6 needs macOS 26.6 or later ([App Store](https://apps.apple.com/us/app/imovie/id408981434), updated November 18, 2026). It can silence a word but can't generate a tone, so you bring the bleep.

### Step 1: Silence the word

1. Add the video to a movie project's timeline.
2. **Hold R and drag across the word.** Start a little before it and end a little after.
3. Drag the volume line inside that range all the way down.

These steps follow [Apple's iMovie volume guide](https://support.apple.com/guide/imovie/mov3b5ded23e/mac). iMovie "automatically adds a fade" at the edges of the range. Our tip: the extra margin keeps the start of the word from leaking through that fade.

### Step 2: Get a bleep sound

Apple's iMovie guides don't name a bleep among its sound effects. Make a 1 kHz tone in Audacity, a free audio editor ([Audacity manual](https://manual.audacityteam.org/man/tone.html)):

1. Choose **Generate > Tone**.
2. Set **Waveform** to Sine and **Frequency** to 1000 Hz.
3. Lower **Amplitude** from the default 0.8 to about 0.3. At 0.8 the tone is close to full volume and can drown out the voice.
4. Export it as a WAV file.

<!-- UNIQUE INSIGHT: Audacity's default amplitude of 0.8 peaks near -1.9 dBFS (20 x log10 0.8). An amplitude of 0.3 peaks near -10.5 dBFS, the same peak level the drag-and-drop app uses for its speech-level tone. -->

### Step 3: Lay the bleep over the word

1. Drag the WAV file into the timeline, just under the clip, lined up with the silenced range. A sound dropped under a clip stays attached to it ([Apple](https://support.apple.com/guide/imovie/mov91a895a64/mac)).
2. Drag the sound's end so it covers only the silenced range.

Repeat steps 1 and 3 for each word.

### Step 4: Export

Choose **File > Share > File**. Pick a resolution (up to 4K) and a quality preset, or choose Custom to set the bitrate while iMovie shows the estimated file size ([Apple](https://support.apple.com/guide/imovie/move6e0cb2ad/mac)).

**Check:** play the exported file and listen to every bleep.

## Method 2: Drag-and-drop app (free)

YummyOrange is a free, open-source (MIT) Mac app that bleeps words straight from a drag, with the tone built in. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Start dragging the video and press **⌘ Command**. Let go on **Bleep…** in the wheel that opens under the pointer.
2. Press **Space** to play. Drag across each word, or press **I** and **O** to mark it. **⌘ +** zooms in so you can set the edges closely.
3. Choose **Tone** or **Silence**, then play it back.
4. Click **Save**.

![The Bleep window on a Mac shows Tone and Silence buttons at the top, the video in the middle, and a film strip and speech waveform below with one word marked for bleeping.](app-still.webp)

**Check:** a copy such as "interview bleeped.mp4" appears beside the original.

- **The tone:** a steady 1 kHz bleep at about speech loudness, starting without a click.
- **The picture isn't re-encoded.** It's copied as is, except rare old videos such as early FLVs. Only the sound is re-encoded, at about its original bit rate.
- **You still mark each word.** The app doesn't find them for you.
- **Nothing is uploaded.** Everything runs on your Mac.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 3: Final Cut Pro (finds the words)

Final Cut Pro can search your footage for a spoken word, so you don't have to scrub for it. It costs $299.99 once, or comes with Apple Creator Studio for $12.99 a month or $129 a year. It needs macOS 15.6 or later ([Apple](https://www.apple.com/final-cut-pro/specs/)).

<!-- UNIQUE INSIGHT: Pairs Final Cut Pro's Transcript Search (to find each word) with its built-in Test Oscillator effect (to make the 1 kHz tone). None of the ranking pages in the research uses either feature. -->

### Find the word

- Type the word into **Transcript Search**. It finds spoken words in your footage ([Apple release notes](https://support.apple.com/102825)).
- It needs Final Cut Pro 12.0 or later on a Mac with Apple silicon.
- **Languages:** Apple's 13.0 release notes add 23 more languages on macOS 27 or later. The [specs page](https://www.apple.com/final-cut-pro/specs/) still says U.S. English only.

### Silence it and add the tone

1. Press **R** and drag a range over the word.
2. Choose **Modify > Adjust Volume > Silence (-∞)** ([Apple](https://support.apple.com/guide/final-cut-pro/verc1fabb77/mac)).
3. Apply the built-in **Test Oscillator** audio effect to a short clip at the word, cut to the word's length. It plays a 1 kHz tone by default ([Apple](https://support.apple.com/guide/final-cut-pro-logic-effects/lgex93892b2c/mac)).

**Check:** play each bleep. You should hear the tone, never the start of the word.

- Apple's guides cover finding words, not bleeping them automatically. Repeat these steps for each word.
- Want a different pitch? The oscillator goes from 1 Hz to 22 kHz, and sine is one of its waveforms.

## Method 4: Premiere Pro (bleeps a word list)

Premiere Pro bleeps every word on a list you type, using its automatic transcript ([Adobe](https://www.adobe.com/learn/premiere-pro/web/text-based-editing-censor-effect), January 12, 2026).

1. Turn on **Automatic transcript**.
2. Choose **Window > Text-Based Editing Workspace**.
3. Add your words under **Censored words**.
4. Choose **Apply Effect > Bleep**.

**Check:** listen through. A word you didn't list stays in.

- Premiere doesn't detect swearing by itself. It only bleeps the words on your list.
- It's a paid Adobe app.

## Method 5: Online tools

Browser tools bleep without an install, but some send your video to their servers.

- **Kapwing** is cloud based: you upload the video from your Mac or by URL ([Kapwing](https://www.kapwing.com/tools/censor)).
- **Free-plan limits:** Kapwing's [pricing page](https://www.kapwing.com/pricing) lists 2 GB uploads, 4-minute exports, 720p and a watermark. Its [help page](https://www.kapwing.com/help/is-kapwing-free/) lists lower caps (250 MB, 1 minute).
- **bleepthat.sh** says its browser mode runs on your device for short files, and longer files go to its cloud ([bleepthat.sh](https://bleepthat.sh/blog/how-to-bleep-words-in-video)).
- **Our tip:** read a tool's privacy policy before you upload anything private.

## Common mistakes

- **A range that hugs the word.** iMovie fades the volume at the range edges, so the word's first sound can slip through. Start a little early and end a little late.
- **Deleting the word's sound instead of muting it.** Cutting a slice out of the audio alone can push the sound after it out of sync with the picture. Mute or silence the range instead.
- **A bleep louder than the voice.** Audacity's default amplitude, 0.8, is close to full volume. Lower it and match the voice by ear.
- **Swearing left in the title or thumbnail.** YouTube treats that more harshly than bleeped speech (see below).

![Diagram comparing a silenced range that hugs a word, which lets the start of the word leak through the fade, with a slightly wider range where a 1 kHz bleep covers the whole word.](bleep-range.svg)

*Our own diagram.*

## Do bleeped videos still earn YouTube ads?

Yes. YouTube's advertiser-friendly guidelines list "abbreviated or obscured profanity" in the title, thumbnail or video among content that can earn ad revenue ([YouTube Help](https://support.google.com/youtube/answer/6162278?hl=en)).

- **Strong swearing in the title or thumbnail:** no ads.
- **Unbleeped strong swearing in most sentences:** limited ads.
- **The old "first 7 seconds" rule is gone.** YouTube dropped it in July 2025, [Engadget reported](https://www.engadget.com/apps/youtube-will-no-longer-limit-ads-on-videos-that-drop-the-f-bomb-early-124519205.html), and the current guidelines don't mention it.

## FAQ

### Can a Mac bleep swear words automatically?

Not on its own. None of the tools here decides what counts as a swear word. Final Cut Pro finds the words you search for, Premiere bleeps the words on your list, and in iMovie and the drag-and-drop app you mark each word yourself.

### Should I bleep the word or cut it out?

Our rule of thumb: bleep it when the sentence around it matters. If the word sits at the very start or end, [trimming it off](https://yummyorange.com/blog/trim-video-on-mac) is cleaner.

### Can I bleep a podcast or audio file?

Yes. The drag-and-drop app opens MP3, M4A and WAV files with just the waveform, and the bleeped copy keeps the same format. Audacity also edits audio files directly.

### How do I hide a name that also shows on screen?

A bleep only covers the sound, so blur the name in the picture too. See [how to blur part of a video](https://yummyorange.com/blog/blur-part-of-video-on-mac). In the drag-and-drop app, **Redact…** blurs a face or a name.

## The bottom line

Silence the word, cover it with a 1 kHz tone, and play it back before you share. iMovie does it for free, and Final Cut Pro saves time when there are lots of words to find.

More video guides:

- [Split a video into parts](https://yummyorange.com/blog/split-video-into-parts-on-mac)
- [Email a video that's too large](https://yummyorange.com/blog/compress-video-for-email-on-mac)
- [Turn a video's sound into an MP3](https://yummyorange.com/blog/video-to-mp3-on-mac)

*Cover photo: [“Home-studio recording setup for Kathabhidhana”](https://commons.wikimedia.org/wiki/File:Home-studio_recording_setup_for_Kathabhidhana.jpg) by Subhashish Panigrahi, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
