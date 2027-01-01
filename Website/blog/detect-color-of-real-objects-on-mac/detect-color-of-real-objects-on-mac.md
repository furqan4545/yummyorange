---
title: "Detect a Real Object's Color on a Mac and Get Its Hex Code"
description: "Hold a real object to your MacBook's screen to read its color and copy its hex code. Plus phone apps, color sensors and Digital Color Meter, compared."
date: "2026-12-16"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/detect-color-of-real-objects-on-mac"
slug: "detect-color-of-real-objects-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "The “How it sees color” screen in YummyOrange's Detect Colors shows the screen shining white light on an object, the object bouncing back its own color, and the light sensor beside the camera reading it."
tags: ["hex code", "color picker", "MacBook", "True Tone", "Digital Color Meter"]
lastUpdated: "2026-12-16"
---

To get the hex code of a real object with a MacBook, hold the object over the camera at the top of the screen, touching the glass or just above it, and let the light sensor beside the camera read it. Detect Colors in YummyOrange, our free app, does this: the screen lights the object, the sensor reads the color that bounces back, and the hex code is copied for you.

No Apple silicon MacBook? A color app on your phone can read a hex from the camera or name the closest paint. A handheld color sensor, or a photo plus the Mac's Digital Color Meter, can give you a hex code too. Each one reads color in a different way, and the light that falls on the object changes the answer.

> **Key Takeaways**
>
> - **On a MacBook:** Detect Colors in YummyOrange (free, made by us) reads an object held over the camera and copies its hex code. The camera stays off. It runs on Apple silicon MacBook Air and MacBook Pro models.
> - **Phone apps are the easiest.** Color-picker apps read a hex from the camera, and paint apps name the closest paint rather than measuring a hex. Either way, the camera's automatic exposure and white balance, plus the room's light, change the result.
> - **Handheld sensors bring their own light,** so the room's light doesn't change their readings the way it changes a camera's. You have to buy the device, and it works through a phone app.
> - **Digital Color Meter reads only pixels on the screen.** If you read a photo of the object, the camera's errors carry over.
> - **A hex code is a screen color (sRGB), not a fact about the object.** For an exact paint match, use the paint store's tools.

## Which method should you use?

Each method lights the object differently, and that light shapes the code you get. Pick by the device you have and how exact you need to be.

<!-- UNIQUE INSIGHT: Ranking guides list color apps by brand. This table sorts the four methods by what lights the object and what actually gets read, which explains why their codes differ. -->

| Method | What it reads | What lights the object | The catch | Best for |
|---|---|---|---|---|
| Detect Colors (ours) | Light bounced off the object, read by the MacBook's light sensor | The MacBook's screen, with the room's light subtracted | Apple silicon MacBook Air or MacBook Pro only; an estimate; very dark things fail | A quick hex of an object on an Apple silicon MacBook |
| Phone color or paint app | Camera pixels | The room's light | Paint apps give the closest paint, not a measured hex; auto exposure and white balance shift the result | A rough hex, or choosing a paint to buy |
| Handheld color sensor | Light reflected from the object, pressed flat | Its own built-in light | You buy a device; it uses a phone app | Repeatable readings of flat, matte samples such as paint chips |
| Photo + Digital Color Meter | Screen pixels of the photo | Whatever lit the photo | Keeps the camera's errors | Any Mac, a rough hex |

## Method 1: Detect Colors in YummyOrange (MacBook)

YummyOrange is a free, open-source (MIT) menu-bar app for the Mac, and its Detect Colors tool reads the color of a real object. Disclosure: we make it. It needs macOS 13 Ventura or later on Apple silicon.

Detect Colors also needs a MacBook with True Tone: a MacBook Pro from 2018 on, or a MacBook Air from 2019 on. In practice, that's any Apple silicon MacBook Air or MacBook Pro, with the lid open. To check a Mac for True Tone, open **System Settings > Displays** and look for the True Tone switch ([Apple](https://support.apple.com/102147)). An Intel MacBook may have the switch but still can't run YummyOrange, which needs Apple silicon.

1. Click the YummyOrange icon in the menu bar and choose **Tools > Detect Colors**. Use YummyOrange 1.0.22 or later, which reads things held just above the glass.

    ![The YummyOrange menu-bar menu with Tools open and Detect Colors highlighted in the Tools submenu, above Detected Colors.](menu-tools-detect-colors.webp)

2. The page fills your MacBook's screen. Hold the object over the camera at the top of the screen, right where it glows. It can touch the glass or sit just above it.

    ![The Detect Colors page on a MacBook shows a white screen that says "Hold something over the camera" and "Right where it glows, touching or just above it", with key hints along the bottom and the live sensor numbers marked "camera off".](detect-colors-page.webp)

3. Keep it there for a moment. The screen blinks once.
4. The color fills the screen and shows its hex code in large type. The code is already copied.

**Check:** the screen shows "Copied" with the code. Press Command-V to paste it anywhere.

[Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

### Keys, messages and what it can read

- **Brightness:** keep it at least halfway up. The screen is the light, and below that level the page asks you to turn it up.
- **C** switches the copied format between hex, rgb and oklch, for example #FFFAC4, rgb(255, 250, 196) or oklch(97.5% 0.069 102.8).
- **W** sets your own white. Hold plain paper, a white shirt or a napkin over the camera, and every color after that is measured against it. Shift-W goes back to the standard white.
- **D** shows your colors as a row of cards. Return copies one, and Delete removes it.
- **Phone screens work.** Detect Colors notices a screen's own light, reads it, and labels the color "from a screen". In our test on a MacBook Pro with M5 Pro in December 2026, a pink photo shown on an iPhone read as #FF8FA8 and was labeled "from a screen". That shows the screen detection working; it isn't an accuracy check.
- **Very dark things can't be read.** Too little light comes back, and the page says "Nothing came back".
- **"A little closer"** means it sees something, but not enough yet. Move it nearer the camera. Held there for a moment, it measures by itself, and Space measures right away.

<!-- ORIGINAL DATA: YummyOrange scan log on a MacBook Pro (M5 Pro, Mac17,12), December 2026: a pink photo shown on an iPhone and held to the MacBook read #FF8FA8 and was labeled "from a screen". -->

### How it works

The screen works as a lamp, and the ambient light sensor works as the meter. The screen shines white light on the object, and the object bounces back light of its own color. The ambient light sensor beside the camera reads that light as three numbers. macOS normally uses this sensor for True Tone and automatic brightness. Apple told MacRumors in 2018 that the MacBook Pro's multichannel sensor sits next to the camera and measures color temperature as well as brightness. Earlier MacBook Pro sensors measured only brightness ([MacRumors](https://www.macrumors.com/2018/07/18/how-true-tone-works-on-2018-macbook-pro/)).

Next, the screen blinks black once. During the blink the sensor sees only the room's light, so Detect Colors subtracts that reading. A 2020 study used the same idea with phone cameras: it subtracted a no-flash photo from a flash photo to remove the room's light ([PLOS ONE](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0230561)). Last, Detect Colors compares the light with a white reference (the standard white, or your own if you set one with W) and turns it into an sRGB color.

The camera stays off. You get no permission prompt, and the reading never leaves your Mac. Detect Colors is based on [nocamera](https://github.com/os6/nocamera) by Cody Collier (MIT License). Press **?** on the page to see this as a diagram, the one at the top of this guide.

### Keep and copy your colors

Detect Colors saves every color it reads. To see them, choose **Tools > Detected Colors** in the YummyOrange menu. This item appears once you've read at least one color.

Ways to copy a color:

- Right after a reading, the code is already on your clipboard. Press Command-V to paste it anywhere.
- Want rgb or oklch instead of hex? Press **C** on the page. Each press switches the format and copies the color again.
- Press **Command-C** on the page to copy the color shown again.
- Later, choose **Tools > Detected Colors** in the YummyOrange menu (note the -ed: this is the list, not the reading page) and click the hex, RGB or OKLCH button next to a color.

    ![The YummyOrange menu-bar menu with Tools open and Detected Colors highlighted in the Tools submenu.](menu-tools-detected-colors.webp)

- On the Detect Colors page, press **D** to see your colors as cards. Pick one with the arrow keys or a click, and press Return to copy it.

    ![Your colors on the Detect Colors page: seven color cards in a row, each with its hex code and number, and the hints "Click or arrow keys to choose, return copies, delete removes, esc goes back".](your-colors-cards.webp)

In the Detected Colors window:

- Colors are listed newest first. Each one has a swatch and copy buttons for hex, RGB and OKLCH. After you copy, the icon turns into a checkmark for a moment.
- Each row shows its number, the date and time, and "from an object" or "from a screen", such as "0012 · Dec 16, 14:05 · from an object".
- Right-click a row for Copy Hex, Copy RGB, Copy OKLCH or Delete.
- Colors stay until you clear them, up to 5,000. **Clear…** asks first, then removes them all.
- The **Detect Colors** button opens the reading page.

![The Detected Colors window lists saved colors, each with a swatch and hex, RGB and OKLCH copy buttons, above the Clear and Detect Colors buttons.](detected-colors-window.webp)

## Method 2: A color app on your phone

A phone app is the easiest method: point the camera at the object and tap. The catch is that the camera and the room's light change the number you get.

- **Color-picker apps read a hex from the camera.** Adobe Capture's App Store listing says you can aim the camera at a scene to capture its colors and find a color by number or hex ([App Store](https://apps.apple.com/us/app/adobe-capture/id1040200189)). It needs a free or paid Creative Cloud membership. The hex comes from the camera image, so it carries the camera's exposure and white-balance errors described below.
- **Paint apps match to their own paints.** In Sherwin-Williams' ColorSnap Visualizer, you tap a photo to find the nearest Sherwin-Williams color ([Sherwin-Williams](https://www.sherwin-williams.com/architects-specifiers-designers/color-matching/color-tools/colorsnap-mobile)). Benjamin Moore's Color Portfolio app has a Color Capture feature that uses the camera to find matching Benjamin Moore colors ([Benjamin Moore](https://www.benjaminmoore.com/en-us/color-portfolio-paint-matching-app)). You get the closest paint in that brand's range. Any hex shown is that paint's published value, not a measurement of your object.
- **The camera changes the picture.** The iPhone camera sets exposure on its own ([Apple](https://support.apple.com/guide/iphone/use-camera-tools-iph3dc593597/ios)). It also has to guess the white balance. Google's camera researchers explain why that's hard: a bluish photo could show a blue object, or white snow under a blue sky ([Google Research](https://research.google/blog/night-sight-seeing-in-the-dark-on-pixel-phones/), 2018).
- **Phones disagree.** A 2020 study found that different phones record different values for the same color, even under identical conditions ([PLOS ONE](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0230561)).
- **Tip:** if you take the photo with the iPhone Camera app, touch and hold the object on the screen first. This turns on AE/AF Lock, which locks exposure and focus ([Apple](https://support.apple.com/guide/iphone/use-camera-tools-iph3dc593597/ios)).

If you need Pantone colors, the Pantone Color Match Card, a printed card you get separately, sits between a camera app and a sensor. You place the sample under the card's center hole and measure it with the phone camera in the Pantone Connect app ([Pantone](https://support.pantone.com/en/how-does-the-pantone-color-match-card-work)).

## Method 3: A handheld color sensor

A handheld sensor sits flat on the object and lights it with its own light. Color meters with a built-in light and a fixed layout take every reading under the same conditions ([Konica Minolta](https://www.konicaminolta.com/instruments/knowledge/color/part1/13.html)). That takes the room's light out of the reading, which a paint-matching camera app doesn't do. You do have to buy the device, and it works through a phone app.

- **Nix Mini 3** gives RGB, HEX and CMYK in the free Nix Toolkit app for iPhone and Android. Pantone, RAL and NCS colors need a premium subscription. It lists at $129 ([Nix](https://www.nixsensor.com/nix-mini/), seen December 2026). Nix says its sensors block out all room light ([Nix](https://www.nixsensor.com/nix-for-paint/)), and its FAQ lists no Mac app ([Nix](https://www.nixsensor.com/faq)).
- **Datacolor ColorReader Pro** lights the sample with six high-CRI white LEDs. Its phone app shows hex, RGB, CIE Lab and paint matches. Datacolor's product page claims "over 92% first-match accuracy" for paint without saying how that figure was measured ([Datacolor](https://www.datacolor.com/colorreader/products/colorreader-pro/)).

## Method 4: A photo and Digital Color Meter

Digital Color Meter comes with macOS, but it reads only pixels on your screen, not the object itself ([Apple](https://support.apple.com/guide/digital-color-meter/welcome/mac)). So you first need to get the object onto the screen.

1. Take a photo of the object in even daylight and [move it to your Mac](https://yummyorange.com/blog/transfer-photos-from-iphone-to-mac). Or skip the photo and show the object live in any app with a camera feed, using the Mac's own camera or Continuity Camera. Continuity Camera turns an iPhone XR or later (iOS 16 or later) into a webcam for a Mac on macOS 13 Ventura or later ([Apple](https://support.apple.com/102546)).
2. Open Digital Color Meter with Spotlight.
3. In the pop-up menu, choose sRGB, because CSS hex codes are sRGB colors ([W3C](https://www.w3.org/TR/css-color-4/)). **View > Display Values** changes the number format ([Apple](https://support.apple.com/guide/digital-color-meter/welcome/mac)).
4. Hold the pointer over the object. Zoom in, or [crop the photo down to the object](https://yummyorange.com/blog/crop-image-on-mac) first, so it fills the window. A larger Aperture Size averages more pixels.
5. Press Shift-Command-C to copy the value as text ([Apple](https://support.apple.com/guide/digital-color-meter/welcome/mac)).

**Check:** paste the value into a note.

This method works on any Mac, including iMacs and Intel Macs. It reads the photo, though, so it keeps the camera errors described in Method 2.

## Tips for a good reading

- **Hold it over the camera and keep it still.** With Detect Colors, cover the glowing spot beside the camera. Touching gives the truest shade; just above the glass reads a little darker, and more than a couple of centimeters away the sensor can't read it at all. A push on the lid doesn't stop a reading, but carrying or tilting the Mac pauses it until you set it down.
- **Take off webcam covers.** Apple warns that covering the camera might interfere with the ambient light sensor ([Apple](https://support.apple.com/en-us/102177)).
- **Read a flat, matte, solid spot.** Nix says its own sensor works best on solid, opaque surfaces, and that textured, patterned, very glossy or soft ones may read less accurately ([Nix](https://www.nixsensor.com/set-up-mini-3/)).
- **Read it two or three times,** then compare the codes in Detected Colors.

## How accurate are these readings?

Detect Colors gives an estimate from a light sensor. It isn't a lab instrument like a spectrophotometer. We haven't measured its accuracy, so we don't give a number.

Its standard white comes from nocamera, which was tested and calibrated on one MacBook Pro, an M5 Max. The sensor and the screen differ between models, so colors may read a little differently on other MacBooks ([nocamera](https://github.com/os6/nocamera)). To measure against your own Mac's sensor rather than the M5 Max it was calibrated on, press **W** and set your own white with plain white paper first.

The light that falls on an object changes its color in every method. A surface can only reflect colors that are in the light shining on it ([Konica Minolta](https://sensing.konicaminolta.eu/mi-en/colourblogtop/colour-blog/lightandilluminants)). Two colors can match under one light and stop matching under another. This is called metamerism ([CIE](https://cie.co.at/eilvterm/17-23-006); [Datacolor](https://www.datacolor.com/business-solutions/blog/what-is-metamerism/)), and it's how paint that matched in the store can look wrong at home.

A hex code describes how to show a color on a screen, in sRGB ([W3C](https://www.w3.org/TR/css-color-4/)). It doesn't describe the object itself. As Sherwin-Williams puts it, "Digital color is only a representation of a physical sample" ([Sherwin-Williams](https://www.sherwin-williams.com/painting-contractors/color/color-tools/colorsnap-match-details/colorsnap-match-pro-faqs)).

For an exact paint match, use the paint store's own tools or a handheld sensor. Sherwin-Williams says that bringing a sample about the size of a quarter or larger to a store gives the highest chance of an exact match ([Sherwin-Williams](https://www.sherwin-williams.com/en-us/project-center/paint/how-to-match-paint-colors)).

## What hex, RGB and OKLCH mean

Detect Colors can copy a pale yellow as #FFFAC4, rgb(255, 250, 196) or oklch(97.5% 0.069 102.8). All three describe the same color. The hex and rgb values are exactly equal, and the oklch numbers are rounded. To use a code in an image, open it in one of [the best free photo editors for Mac](https://yummyorange.com/blog/best-free-photo-editor-for-mac).

- **Hex** is # plus three pairs of digits for red, green and blue. Each pair runs from 00 to ff, which means 0 to 255, and capital letters don't matter ([MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/hex-color); [W3C](https://www.w3.org/TR/css-color-4/)).
- **RGB** writes the same three values as numbers from 0 to 255. Both RGB and hex are sRGB colors ([MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/color_value/rgb)).
- **OKLCH** gives lightness (0% is black, 100% is white), chroma (roughly the amount of color) and a hue angle ([MDN](https://developer.mozilla.org/en-US/docs/Web/CSS/color_value/oklch)). It's built on Oklab, which the W3C calls more perceptually uniform than CIE Lab. That means equal changes in the numbers look like roughly equal changes to the eye ([W3C](https://www.w3.org/TR/css-color-4/)).

## FAQ

### Can I find the color of something with my phone camera?

Yes. Color-picker apps such as Adobe Capture read a hex code from the camera, and paint apps such as Sherwin-Williams ColorSnap Visualizer and Benjamin Moore's Color Capture find the closest paint from a photo. The camera sets exposure and white balance on its own, and the room's light tints the photo, so use the result as a starting point.

### Does Detect Colors work on an iMac or an Intel MacBook?

No. Detect Colors only runs on a MacBook's built-in screen with the lid open, so it won't start on an iMac or any other desktop Mac, and YummyOrange itself needs Apple silicon. On those Macs, use the photo method in Method 4, or a handheld sensor with its phone app. If you have an Intel MacBook Pro from 2018 on or MacBook Air from 2019 on, you can try [nocamera](https://github.com/os6/nocamera), the open-source tool Detect Colors is based on. Its README lists macOS 12 or later, and its author tested it on one M5 Max MacBook Pro, so an Intel MacBook may read colors differently.

### Does Detect Colors turn on the camera?

No. The camera stays off, macOS shows no camera permission prompt, and the reading never leaves your Mac. The light sensor is a separate part beside the camera, and Apple told MacRumors that True Tone doesn't use the camera ([MacRumors](https://www.macrumors.com/2018/07/18/how-true-tone-works-on-2018-macbook-pro/)).

### Can Detect Colors read a phone screen?

Yes. A phone screen keeps shining during the black blink, so Detect Colors recognizes it and reads the screen's own light instead. The result is labeled "from a screen" in Detected Colors.

## The bottom line

With Detect Colors in our free YummyOrange app, an Apple silicon MacBook Air or MacBook Pro can read the hex code of something you hold over its camera, with the camera off and nothing extra to buy. If you need an exact match for paint or fabric, check it with the store's tools or a handheld sensor, and look at a sample in your own light.

Related guides:

- [Transfer photos from iPhone to Mac](https://yummyorange.com/blog/transfer-photos-from-iphone-to-mac), for the photo method in Method 4
- [The best free photo editors for Mac](https://yummyorange.com/blog/best-free-photo-editor-for-mac), to use your new color in an image
- [Crop an image on a Mac](https://yummyorange.com/blog/crop-image-on-mac), to cut a photo down to the object before Method 4

---

**About this guide.** Written by the YummyOrange Team at Epoxlab LLC, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. Sources checked December 2026. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues) or [contact us](https://yummyorange.com/about#contact).
