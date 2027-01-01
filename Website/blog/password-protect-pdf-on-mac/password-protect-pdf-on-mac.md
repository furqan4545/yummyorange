---
title: "How to Password-Protect a PDF on a Mac (Free, No Upload)"
description: "Password-protect a PDF on a Mac with Preview, the Print dialog or a free drag-and-drop app, plus which password keeps people out and how to share it safely."
date: "2026-12-05"
author: "YummyOrange Team"
canonical: "https://yummyorange.com/blog/password-protect-pdf-on-mac"
slug: "password-protect-pdf-on-mac"
site_name: "YummyOrange"
lang: "en"
og_image_alt: "A close-up shows a combination padlock with numbered dials, a stand-in for a PDF password."
tags: ["PDF", "password protect PDF", "Mac", "Preview", "PDF security"]
lastUpdated: "2026-12-05"
---

Preview can lock a PDF for free. Open the PDF, choose **File > Export**, click **Permissions**, tick **Require Password To Open Document**, add an owner password, then click Apply and Save. This works on macOS Monterey or later ([Apple Preview User Guide](https://support.apple.com/guide/preview/password-protect-a-pdf-prvw587dd90f/mac)).

Starting from a Word or Pages file, or locking a batch? The Print dialog or a free drag-and-drop app takes fewer steps.

> **Key Takeaways**
>
> - **Built in:** Preview's File > Export > Permissions (macOS Monterey or later), or Save as PDF > Security Options in any app's Print dialog.
> - **Set an open password.** An owner password alone limits printing and editing, but anyone can still open the file.
> - **Send the password another way,** never in the same email as the PDF.
> - **Keep an unlocked original.** You need the password to remove it, so if you forget it, you're locked out too.
> - **Keep private files off upload sites.** Adobe's free online tool sends your PDF to its servers.

## Which method should you use?

Every option here except Adobe's online tool runs on your Mac, with nothing uploaded.

| Method | Cost | Uploads your PDF? | Good to know |
|---|---|---|---|
| Preview | Free, built in | No | Open password plus print and edit limits |
| Print dialog | Free, built in | No | Works in any app that prints |
| Drag-and-drop app | Free, open source | No | Locks several PDFs in one drag; no print limits |
| Adobe Acrobat online | Free | Yes | Removing the password later needs Acrobat Pro or a trial |
| Adobe Acrobat desktop | Paid | No | Password or certificate |

## Method 1: Preview (built in)

Preview sets both passwords in one dialog. These steps are for macOS Monterey 12 or later ([Apple Preview User Guide](https://support.apple.com/guide/preview/password-protect-a-pdf-prvw587dd90f/mac)).

1. Open the PDF in Preview and choose **File > Export**.
2. Give the copy a new name. The original stays unlocked.
3. Click **Permissions**.
4. Tick **Require Password To Open Document** and type the password twice.
5. Optional: tick what people may do without the owner password, such as print or make changes.
6. Type an **Owner Password**. It can match the open password.
7. Click **Apply**, then **Save**.

**Check:** open the new copy. Preview asks for the password.

- **Big Sur or Catalina?** There's no Permissions button. Choose File > Export, tick **Encrypt** and type the password twice ([Apple Preview User Guide, macOS Big Sur](https://support.apple.com/guide/preview/password-protect-a-pdf-prvw587dd90f/11.0/mac/11.0)).

<!-- UNIQUE INSIGHT: Apple's own guides show the Encrypt checkbox on macOS Big Sur and Catalina and the Permissions button from Monterey on. The research packet found no ranking guide that explains this version difference. -->

## Method 2: The Print dialog (any app)

Any Mac app that prints can save a password-protected PDF, so Pages, Word or Safari can make a locked PDF in one pass ([Apple Mac User Guide](https://support.apple.com/guide/mac-help/save-a-document-as-a-pdf-on-mac-mchlp1531/mac)).

1. Choose **File > Print**.
2. Open the **PDF** pop-up menu and choose **Save as PDF**.
3. Click **Security Options**.
4. Tick the option to require a password to open the document, and type the password.
5. Confirm, name the file and click **Save**.

**Check:** open the saved PDF. Preview asks for the password.

- **More locks:** the same options can also require a password to copy content or to print.
- **Starting from photos or scans?** [Combine them into one PDF](https://yummyorange.com/blog/jpg-to-pdf-on-mac) first.

## Method 3: A free drag-and-drop app (several PDFs at once)

Drag the PDF, press ⌘ Command, let go on Add Password. That's YummyOrange, a free, open-source (MIT) Mac app. Disclosure: we make it. It needs macOS 13 Ventura or later on an Apple silicon Mac and takes about 7 MB.

1. Start dragging the PDF (or several).
2. Press **⌘ Command**. The Tools wheel opens under the pointer.
3. Let go on **Add Password**.
4. Type the password twice and click **Protect**.

**Check:** "name protected.pdf" appears beside the original, which stays as it was.

![A PDF is being dragged on a Mac, with the Tools wheel open under the pointer, which rests on Add Password among the other PDF tools.](app-demo.gif)

- **Several PDFs:** each gets its own protected copy, all with the same password.
- **One password, full access:** it opens the PDF fully and sets no print or copy limits. Need those? Use Preview's Permissions.
- **Private:** everything runs on your Mac. Nothing is uploaded.
- [Download the free app](https://yummyorange.com/#download) or [read the source on GitHub](https://github.com/furqan4545/yummyorange).

## Method 4: Adobe Acrobat (online or paid)

Acrobat's online tool is free but uploads your PDF. The desktop app is paid.

- **Online:** your PDF goes to Adobe's servers. Adobe deletes it unless you sign in to save it ([Adobe](https://www.adobe.com/acrobat/online/password-protect-pdf.html)).
- **Removing it later:** the free online tool can't. You need Acrobat Pro or a 7-day trial ([Adobe](https://www.adobe.com/acrobat/online/password-protect-pdf.html)).
- **Desktop:** choose **Tools > Protect**, then pick a password or a certificate ([Adobe](https://www.adobe.com/acrobat/how-to/pdf-file-password-permissions.html)).
- **Our advice:** keep tax forms, IDs and bank statements on your Mac and use Methods 1 to 3.

## Open password or owner password?

Use an open password to keep people out. A PDF can carry two passwords, and only the open password encrypts the file ([qpdf manual](https://qpdf.readthedocs.io/en/12.2/encryption.html), [Adobe](https://www.adobe.com/au/acrobat/hub/how-secure-are-pdf-passwords.html)).

- **Open (user) password:** encrypts the PDF. Without it, the file won't open.
- **Owner (permissions) password:** limits printing, copying and editing. On its own, it lets anyone open and read the file.
- **Owner limits work on trust.** The qpdf manual says only software that chooses to honor them enforces them.
- **Want limits too?** Set both passwords in Preview.

<!-- UNIQUE INSIGHT: Competing guides walk through the owner-password checkboxes without warning that an owner password alone leaves the PDF readable by anyone. The research packet found no top-ranking page that says so; qpdf's manual is the source for the point. -->

## How strong is PDF password protection?

That depends on the encryption and on your password. Apple doesn't say which encryption Preview uses, so your password is the part you control.

- **Encryption:** 40-bit RC4 is insecure whatever the password. Of the options PDFs use, only AES-256 counts as secure ([qpdf manual](https://qpdf.readthedocs.io/en/12.2/encryption.html)).
- **The standard agrees:** PDF 2.0 (ISO 32000-2) encourages AES-256 only ([Library of Congress](https://loc.gov/preservation/digital/formats/fdd/fdd000474.shtml)).
- **Length:** Adobe suggests 10 to 12 characters or more ([Adobe](https://www.adobe.com/au/acrobat/hub/how-secure-are-pdf-passwords.html)).
- **Passphrases help:** NIST calls them "often an effective way to create a longer password" ([NIST SP 800-63B-4](https://pages.nist.gov/800-63-4/sp800-63b/passwords)). String a few unrelated words together.
- **Need AES-256 by name?** Use a tool that lets you choose it, such as the free command-line tool qpdf.

<!-- UNIQUE INSIGHT: Apple documents neither Preview's encryption algorithm nor its key length. The research packet found no ranking guide that mentions this. -->

## How do you share a protected PDF safely?

Send the password a different way from the file. The UK Information Commissioner's Office (ICO) puts it plainly: "Do not include the password within the same email as the encrypted file attachment" ([ICO](https://cy.ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/security/encryption/encryption-scenarios)).

- **Emailing the PDF?** Text the password, call, or say it in person.

![A laptop locked shut with a chain and padlock carries the captions 'My PDF: password protected' and 'Also me: password is in the same email'.](meme-locked-laptop-pdf.jpg)

*Base photo: [“Locked computer laptop”](https://commons.wikimedia.org/wiki/File:Locked_computer_laptop.jpg) by Santeri Viinamäki, [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0), via Wikimedia Commons; caption added; shared under the same licence.*

## How do you change or remove the password?

Open the PDF with its password, then use the tool that set it.

### In Preview

Choose **File > Edit Permissions** to change the password or what people may do. Changes apply the next time the PDF opens ([Apple Preview User Guide](https://support.apple.com/guide/preview/password-protect-a-pdf-prvw587dd90f/mac)).

- **Removing it:** Apple's current guide doesn't cover this. Its Big Sur guide says to export again with Encrypt turned off ([Apple](https://support.apple.com/guide/preview/password-protect-a-pdf-prvw587dd90f/11.0/mac/11.0)).

### In the drag-and-drop app

Drag the locked PDF and press ⌘ Command. Add Password becomes **Remove Password**. Let go on it and type the password.

![The Tools wheel sits open under a dragged PDF on a Mac, with the pointer on Add Password.](app-still.webp)

*The wheel for an unlocked PDF. On a locked one, Add Password becomes Remove Password.*

### If you forget the password

Neither tool gets you back in. Preview needs the password to open the file, and the app's Remove Password doesn't guess or crack it. Keep an unlocked original somewhere safe.

## Next steps

- [Edit the PDF's text](https://yummyorange.com/blog/edit-pdf-on-mac) before you lock it.
- [Compress the PDF to 1 MB](https://yummyorange.com/blog/compress-pdf-to-1mb-on-mac) first if it's too big to email.
- [Convert a PDF to Word](https://yummyorange.com/blog/pdf-to-word-on-mac) when someone needs to edit it, not just read it.

*Written by the team behind the drag-and-drop app in Method 3. Steps follow Apple's Preview and Mac User Guides as of December 2026.*

*Cover photo: [“Close-up of a padlock with number combination (50724043466)”](https://commons.wikimedia.org/wiki/File:Close-up_of_a_padlock_with_number_combination_(50724043466).jpg) by Ivan Radic, [CC BY 2.0](https://creativecommons.org/licenses/by/2.0), via Wikimedia Commons.*

---

**About this guide.** Written by the YummyOrange Team, who make YummyOrange. Researched from the sources linked above, drafted with AI (Anthropic’s Claude) and scored by a 100-point review before publishing. [How the YummyOrange Team writes and checks guides](https://yummyorange.com/about#how-we-write). Spotted a mistake? [Report it on GitHub](https://github.com/furqan4545/yummyorange/issues).
