---
title: "How to Make a Talking AI Avatar from One Photo, Free"
description: "Turn one photo and your voice into a video of you talking, for $0. Exact steps for LongCat on Kaggle or your own Mac, real run times, and fixes for bad results."
date: "2026-12-29"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/talking-ai-avatar-from-photo"
slug: "talking-ai-avatar-from-photo"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A face torn down the middle like a photo: the left half is a real video frame of a man, the right half is the AI avatar made from one photo of him."
tags: ["AI avatar", "lip sync", "LongCat", "Kaggle", "Claude Code"]
lastUpdated: "2026-12-29"
---

To make a talking AI avatar for free, give LongCat-Video-Avatar 1.6 one photo of your face and one recording of your voice. It's an open-source model that draws a video of you saying those words. Without a strong computer, run it on Kaggle, which lends you a graphics card (GPU) for free in the browser.

We made this 11-second clip that way. The person in it never said these words on camera:

![An 11-second AI video of a man in a white t-shirt who says the video is not the real him. It was made from one photo and a voice file.](ai-clip.mp4)

> **Key Takeaways**
>
> - **You need two files:** one photo with your teeth showing, and one voice recording with a little silence at the start.
> - **No strong computer? Use Kaggle.** It cost $0. Our 11-second clip took 29 minutes in best quality, or 12 minutes in fast mode, plus about 6 minutes of setup.
> - **On a Mac, it needs a lot of memory.** It used about 30 GB on our 48 GB Mac. We haven't tested a smaller one.
> - **The photo decides the result.** The avatar keeps the pose and the teeth it sees in the photo.
> - **Use only your own face and voice,** or ask first, and label the video as AI when you post it.

## Which free way should you use?

Use Kaggle, unless you have a Mac with 48 GB of memory. We tried the free ways in December 2026, and this is what happened.

| Way | What's free | What happened in our test |
|---|---|---|
| Kaggle | 30 GPU hours a week | Worked. 11 seconds took 29 minutes (best) or 12 minutes (fast), plus about 6 minutes of setup |
| Your own Mac | Everything | Worked on a Mac with 48 GB of memory. 11 seconds took 52 minutes, or 24 minutes in fast mode |
| Hugging Face Space | 5 GPU minutes a day | Did not finish. Our 5-second video stopped at step 7 of 8 |
| Google Colab | A free plan with limits | Not tested. We found nobody showing this model running there for free |

The 30 hours come from Kaggle's own settings screen when we used it. The 5 minutes a day is Hugging Face's published limit for free accounts ([Hugging Face](https://huggingface.co/docs/hub/spaces-zerogpu)).

## Step 1: Take the right photo

The avatar copies your photo, so this step matters most.

1. Hold the phone at eye level and look straight into the lens.
2. Keep your head level. The avatar holds that pose for the whole video. Our first photo had the chin up, and the avatar stared at the ceiling from start to end.
3. Let your teeth show, like when you talk. With a closed mouth, the AI has to make up your teeth.
4. Use soft daylight, and keep your hands out of the picture.

![Two close-ups of the same man's mouth. On the left, the AI gave him straight, perfect teeth because his mouth was closed in the photo. On the right, his real teeth with a small gap.](teeth.webp)

**Tip:** film yourself talking for a minute and pick one good frame. It looks more natural than a posed smile. If there's too much room around you, [crop the photo](https://yummyorange.com/blog/crop-image-on-mac) so your head and shoulders fill it.

## Step 2: Record your voice

Record your voice in a quiet room, and leave about 0.4 seconds of silence before the first word. Without that gap, the lips start too late.

![A sound wave of the voice file. The first 0.4 seconds are flat and marked in yellow, then the voice begins.](silence.webp)

- Save it as WAV or MP3. If you filmed yourself, you can [take the sound out of the video](https://yummyorange.com/blog/video-to-mp3-on-mac).
- Cut away noise at the end by [trimming the audio](https://yummyorange.com/blog/trim-audio-on-mac), but keep the silence at the start.
- Make a 3 or 4 second test first. If the face looks wrong, change the photo before you wait for the long video.

## Step 3: Make the video on Kaggle

Kaggle runs the model on its own computers, so your laptop can be old. You need a free account.

1. Open the [LongCat Video Avatar 1.6 notebook](https://www.kaggle.com/code/unlockbulk/longcat-video-avatar-1-6-talking-singing-vi) by Unlock Bulk and sign in.
2. Press **Copy & Edit**. This makes your own copy.

    ![The LongCat Video Avatar 1.6 notebook page on Kaggle, with the Copy & Edit button circled in red.](kaggle.webp)

3. Verify your phone number when Kaggle asks. We had to do this before we could turn on the GPU and the internet.
4. In the settings on the right, set **Accelerator** to **GPU T4 x2** and turn **Internet** on.
5. Press **Run All**. Setup took about 6 minutes for us. It downloads about 37 GB to Kaggle, not to your computer.
6. Open the link the notebook prints at the end. That's the app where you make the video.
7. Add your photo and your voice, then paste the prompt from below.
8. Set the longest video length a little above your voice. It starts at 10 seconds and cuts off the rest.
9. Pick the fast mode for a test and **Best (8 steps)** for the final video, then start it.
10. Download the video and stop the session. A running session keeps using your free hours.

**Check:** play the video with sound. The lips should close on "m", "b" and "p".

The app link works for anyone who has it while the session runs, so don't share it.

### The prompt we used

Change the clothes and the room so they match your photo:

```
Close-up selfie video of a person in a plain white t-shirt, sitting in a bright room.
The phone is at eye level. The chin stays down and the head stays level, and they look
straight into the lens with calm open eyes. They talk to a friend in a relaxed voice,
with small calm mouth movements. While they talk they nod, turn and tilt the head a
little and lean in, like in a real phone video. Only the head and shoulders are visible,
the arms stay out of view. Soft daylight, static camera, sharp focus on the face.
```

## Or run it on your Mac with Claude Code

If your Mac has 48 GB of memory, you can keep everything on your own computer. We asked Claude Code to do the setup. Keep about 30 GB of disk space free, close other big apps, and paste this into Claude Code:

```
Set up LongCat Video Avatar 1.6 on this Mac in one new folder, and make my photo talk.
Project: https://github.com/meituan-longcat/LongCat-Video
Small Mac version of the model: https://huggingface.co/mlx-community/LongCat-Video-Avatar-1.6-q4
Mac code that uses less memory: https://huggingface.co/SarthakRawool/LongCat-Video-Avatar-1.6-MLX-8bit-LowMem
That code expects the 8-bit files, so change it to read the 4-bit files.
My photo: PATH/photo.png
My voice: PATH/voice.wav
First check how much memory I have and tell me if it will fit.
Then make a 3.7 second test and show it to me before the long video.
```

Replace the two PATH lines with your own files.

## What to do if it looks wrong

Most problems come from the photo or the start of the sound.

| Problem | Fix |
|---|---|
| Fake, perfect teeth | Use a photo where your real teeth show |
| Lips start late | Add 0.4 seconds of silence before the voice |
| Looks up or down the whole time | Use a photo with a level head |
| Mouth moves too much | Use Best (8 steps), not the fast mode |
| A hand pops up | Crop the photo tighter, or try another seed number |
| The end is cut off | Raise the longest video length |
| Looks a bit soft | It's made at 480p, so make it bigger afterwards with an upscaler |

Even a good result isn't perfect. In our clip, the head moves less than a real person's, and the mouth is a little too fast.

## How does it get the lips right?

LongCat listens to your voice and draws 25 new pictures of you for every second. It draws the whole face each time, not only the mouth, so the cheeks and the chin move with the lips. That's why it needs so much memory and time.

The code and the model are both under the MIT license ([GitHub](https://github.com/meituan-longcat/LongCat-Video); [Hugging Face](https://huggingface.co/meituan-longcat/LongCat-Video-Avatar-1.6)), which allows business use too.

## FAQ

### Is it really free?

Yes. We paid $0 on Kaggle and $0 on our own Mac. On Kaggle you pay with time: the free hours run out for the week, and you wait about half an hour for 11 seconds in best quality.

### Can it run on a Mac with 16 GB of memory?

We wouldn't try it. It used about 30 GB on our Mac, so 16 GB is far too little. Use Kaggle instead.

### Can I make an avatar of someone else?

Only if they said yes. A video of a person saying words they never said can hurt them, and many apps have rules against it.

### Do I need to tell people it's AI?

Yes, tell them. Instagram, TikTok and YouTube all have an AI label for realistic videos like this one. Turn it on when you post.

## The bottom line

Take one level photo with your teeth showing, record your voice with a short silence at the start, and let Kaggle do the heavy work. Test 3 or 4 seconds first, then make the long one.

Related guides:

- [Crop an image on a Mac](https://yummyorange.com/blog/crop-image-on-mac), to get your photo ready
- [Trim audio on a Mac](https://yummyorange.com/blog/trim-audio-on-mac), to clean up your voice file
- [Compress files on a Mac](https://yummyorange.com/blog/compress-files-on-mac), to make the finished video smaller

---

**About this guide.** Written by the YummyOrange Team at Epoxlab LLC, who make YummyOrange. The steps, times and pictures come from our own runs on 29 December 2026. Drafted with AI (Anthropic’s Claude). LongCat is made by Meituan, and we're not connected to Meituan, Kaggle or the notebook's author. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
