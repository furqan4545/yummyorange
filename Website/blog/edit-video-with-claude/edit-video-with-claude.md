---
title: "How to Edit a Talking Video with Claude (Free Skill)"
description: "Give Claude your raw talking video and get back a finished vertical reel. How to install the free skill, what to give Claude, and prompts to copy."
date: "2027-01-01"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/edit-video-with-claude"
slug: "edit-video-with-claude"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "Three pictures of the same man in a green shirt: the raw video, the raw video with green template lines on top, and the finished video with a caption under his chin."
tags: ["Claude", "Claude Code", "video editing", "captions", "Instagram Reels"]
lastUpdated: "2027-01-01"
---

To edit a talking video with Claude, install the free Talking Head Editor skill in Claude Code, put your raw video in a folder, and ask Claude to edit it. It cuts your mistakes and long pauses, puts your eyes at the right height, adds captions under your chin, and saves a finished vertical video.

We gave it 54 seconds of raw video. This is what came back, with no editing app:

![A 7-second finished video of a man in a green shirt. Captions sit right under his chin, and pictures appear below them.](finished-clip.mp4)

> **Key Takeaways**
>
> - **You only need one thing:** your raw video. A script, pictures and a song are extra.
> - **You need Claude Code.** That's Claude on your computer, not the normal chat. The skill is free, but Claude Code needs a paid Claude plan.
> - **Install takes one message.** You paste it, and Claude does the rest.
> - **Every video gets the same look.** Your eyes, words and pictures always sit in the same places.
> - **We ran it on a Mac.** It's written for Windows and Linux too, but we haven't tried those yet.

## What does the skill do?

It follows the screen template Robert McKeaveney shows in [this reel](https://www.instagram.com/reel/Dg6x99WzwX5/).

- **Cuts:** it keeps your last full try of every line and cuts pauses longer than 0.2 seconds.
- **Eyes:** it moves the picture so your eyes sit about a third of the way down.
- **Words:** 1 to 3 words at a time, right under your chin.
- **Pictures:** above your head or under your words, never under the app's buttons.
- **Sound:** it cleans your voice, and adds quiet music if you want it.

![On the left, the raw video, 54 seconds long, with the man looking away. On the right, the finished video, 10 seconds long, with a caption and a picture.](before-after.webp)

## Step 1: Get Claude Code

1. Download the [Claude desktop app](https://claude.com/download) and sign in.
2. Open the **Code** tab. You need a Pro, Max, Ultra, Team or Enterprise plan for it ([Claude Code docs](https://code.claude.com/docs/en/desktop-quickstart)).
3. Make a new folder, for example `my-video`, and open it in the Code tab.

**Already use Claude Code in the terminal?** That works too.

## Step 2: Install the skill

Paste this into Claude Code:

```
Install the skill from
https://github.com/furqan4545/VideoEditing/tree/main/.agents/skills/talking-head-editor
into ~/.claude/skills/talking-head-editor
Then check that uv and ffmpeg are installed, and help me install them if not.
```

- **uv and ffmpeg** are two free tools the skill needs. Claude asks you before it installs them.
- When it's done, **start a new session**, so Claude finds the skill.

**Check:** ask "Do you have the talking-head-editor skill?" Claude should say yes.

### Or install it yourself

On a Mac with [Homebrew](https://brew.sh), run these two commands in the Terminal:

```
brew install uv ffmpeg
```

```
git clone --depth 1 https://github.com/furqan4545/VideoEditing.git videoediting-tmp && mkdir -p ~/.claude/skills && cp -R videoediting-tmp/.agents/skills/talking-head-editor ~/.claude/skills/ && rm -rf videoediting-tmp
```

On Windows, install the two tools with this command. Then use the message above for the skill:

```
winget install astral-sh.uv Gyan.FFmpeg
```

## Step 3: Film your video

You can't make a head smaller later, so the distance matters most.

![The template: pictures above the head, a green line for the eyes, words under the chin, pictures under the words. The edges and the bottom stay empty.](template.webp)

1. Stand the phone upright, at eye height.
2. Put it 1.5 to 2 times further away than for a selfie.
3. Leave some wall above your head. Keep your chest and hands in the picture.
4. Made a mistake? Say the **whole line** again. The skill keeps your last full try.
5. Film in a quiet room. The skill can't remove a strong echo.

Too close anyway? It still works. Your captions just sit lower.

## Step 4: What to give Claude

Put everything in your folder. Only the first one is a must.

| Give Claude | Do you need it? | Why |
|---|---|---|
| Your raw video | Yes | Straight from the phone, mistakes and all |
| Your script | No | Claude knows the right words and names |
| Pictures or screen recordings | No | They show up when you say the word |
| A song | No | There are two free songs built in |

Then ask. The short version is enough:

```
Edit take.mov with the talking-head-editor skill.
```

The first time takes longer, because it downloads a speech model of about 1.5 GB. After that, our 54-second video needed about 2 minutes of computer time, plus the time Claude takes to think.

### The full prompt

Change the names to your own:

```
Edit take.mov with the talking-head-editor skill.
My script is in script.txt.
Show site.png when I say "my website", and hide it when I say "and then".
Use the song take-this-higher, and let it kick in when I say "completely free".
Add a soft click when I say "one command".
Show me the captions before you make the final video.
```

### More things you can ask

- **Keep my speed:** "Don't speed up my voice." It plays 1.1 times faster unless you say this.
- **Another language:** "I'm speaking Spanish."
- **No music:** "Make it without music."
- **Your own song:** "Use song.mp3. It kicks in at 12 seconds."

## Step 5: Check it and fix it

You get two files: `final.mp4` is your video, and `check.jpg` shows the template on top of it.

![Three pictures from the finished video with the template on top. The eyes sit in the green line.](check.webp)

1. Look at `check.jpg`. Your eyes should sit in the green.
2. Watch the video once with sound.
3. Tell Claude what's wrong, in normal words.

| What you see | What to say |
|---|---|
| A name is spelled wrong | "In the captions, write KodeUI, not code UI" |
| A caption breaks in a strange place | "Put 'design component' in one caption" |
| It used the wrong try | "For line 2, use the try before that one" |
| A word is said twice | "Line 3 starts twice. Cut the first start" |
| A picture stays too long | "Hide site.png when I say 'and now'" |
| The music is too much | "Make it without music" |

## Which music can you use?

- **Free and built in:** "Take this Higher" and "Let's Move" by Michael Ramir C., from [Mixkit](https://mixkit.co/license/#musicFree). Its free license covers social media videos and online ads.
- **Famous songs:** don't put them in the file. Pick them inside Instagram or TikTok when you post.
- The skill also writes `credits.txt`, so you know which songs and sounds are in your video.

## FAQ

### Is it free?

The skill is free, and so are the tools it uses. You pay only for your Claude plan.

### Does my video get uploaded?

No, the editing runs on your own computer. Claude does read the words you said and looks at a few still pictures to check the edit.

### Can I use it in the normal Claude chat?

No. It has to run programs on your computer, so it needs Claude Code.

### Does it work on Windows?

It's written for Windows and Linux too, but we've only run it on a Mac. If something breaks, tell Claude what the error says, and [tell us](https://github.com/furqan4545/VideoEditing/issues).

### Can I use my own font?

Yes. It uses TikTok Sans, which is free. If you own Proxima Nova Semibold, put the file in the skill's `fonts` folder.

## The bottom line

Install the skill once. After that, film, drop the video in a folder, and say "edit this". Film from further away than you think, and say the whole line again when you slip.

Related guides:

- [Trim a video on a Mac](https://yummyorange.com/blog/trim-video-on-mac), for a quick cut without Claude
- [Compress a video for email](https://yummyorange.com/blog/compress-video-for-email-on-mac), if the finished file is too big
- [Make a talking AI avatar](https://yummyorange.com/blog/talking-ai-avatar-from-photo), if you don't want to be on camera

---

**About this guide.** Written by the YummyOrange Team at Epoxlab LLC, who make YummyOrange. The times and pictures come from our own run on 1 January 2027. Drafted with AI (Anthropic’s Claude). We made the skill. The template is Robert McKeaveney's, and we're not connected to him, Anthropic or Mixkit. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
