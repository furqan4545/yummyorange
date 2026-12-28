<p align="center"><a href="https://yummyorange.com"><img src="Website/public/assets/icon-256.webp" width="112" alt="YummyOrange"></a></p>
<h1 align="center">YummyOrange</h1>

## Windows x64

The [Windows port](Windows/) uses WPF and Win32 OLE. Drag a file in Explorer, tap **Shift** to convert, **Ctrl** for tools or **Alt** for actions, then drop on a petal. **Esc** cancels. Click the tray icon for a drop area, or use **Win + Alt + V** for the clipboard.

Build on Windows with the .NET 10 SDK and PowerShell 7.

```powershell
dotnet test Windows/YummyOrange.sln -c Release
pwsh -File Windows/publish.ps1
```

Extract the ZIP in `Windows/publish` and run `YummyOrange.exe`. Run `yo.exe --list` for CLI commands. Some operations need FFmpeg, LibreOffice or yt-dlp. The app asks before downloading a missing helper.

Based on [YummyOrange for Mac](https://github.com/furqan4545/yummyorange) and [YummyOrange for PC](https://github.com/untamed-jr/YummyOrange-PC/tree/a1c5efb841abf2e07740f9e2531f9c165ab317c7) · [MIT](Windows/LICENSE)

## macOS

<p align="center"><b>Drag a file. Tap a key. Drop it on the wheel.</b></p>
<p align="center"><a href="https://github.com/furqan4545/yummyorange/releases/latest/download/YummyOrange.dmg"><img src="https://img.shields.io/badge/Download_for_Mac-E2669C?style=for-the-badge&logo=apple&logoColor=white" alt="Download for Mac"></a></p>
<h2 align="center">⚡ Only a 4.8 MB download. 8 MB on your Mac.</h2>

<p align="center"><img src="docs/media/convert.gif" width="800" alt="A file is dragged, Shift opens the wheel, and dropping it on PDF converts it"></p>

**What it does.** Convert, compress, trim and edit photos, videos, audio, PDFs and documents, or save a video from a link, right where you drag it. The new file lands next to the original. It all runs on your Mac: no account, no uploads.

**Why.** I was tired of opening an app, or worse, a website, every time I needed a JPG instead of a HEIC, a smaller PDF, or the sound out of a video.

**My mission**

> I believe in making simple tools freely accessible to humanity without covering them with a paywall subscription.

<h3 align="center"><kbd>⇧</kbd> Convert &nbsp;·&nbsp; <kbd>⌘</kbd> Tools &nbsp;·&nbsp; <kbd>⌥</kbd> Actions</h3>

<table>
  <tr>
    <td align="center" width="50%"><b>Edit PDF</b><br><img src="docs/media/edit-pdf.gif" alt="A line of a PDF is changed in place"></td>
    <td align="center" width="50%"><b>Compress</b><br><img src="docs/media/compress.gif" alt="A PDF is dropped on Compress"></td>
  </tr>
  <tr>
    <td align="center"><b>Save a video from a link</b><br><img src="docs/media/save-video.gif" alt="A video's address is dragged out of the browser and saved"></td>
    <td align="center"><b>Trim</b><br><img src="docs/media/trim.gif" alt="A video is trimmed on its film strip"></td>
  </tr>
  <tr>
    <td align="center"><b>PDF to Word</b><br><img src="docs/media/pdf-to-word.gif" alt="A PDF is dropped on DOCX"></td>
    <td align="center"><b>Video to MP3</b><br><img src="docs/media/video-to-mp3.gif" alt="A video is dropped on MP3"></td>
  </tr>
  <tr>
    <td align="center"><b>HEIC to JPG</b><br><img src="docs/media/heic-to-jpg.gif" alt="A photo is dropped on JPG"></td>
    <td align="center"><b>Add Background</b><br><img src="docs/media/add-background.gif" alt="A screenshot gets a background, padding, corners and a shadow"></td>
  </tr>
  <tr>
    <td align="center" colspan="2"><b>The Clothesline</b><br><img src="docs/media/clothesline.gif" width="820" alt="New files hang under the notch"></td>
  </tr>
</table>

## Build

```sh
git clone https://github.com/furqan4545/yummyorange && cd yummyorange && ./build.sh
```

[AGENTS.md](AGENTS.md) describes the code. [MIT](LICENSE).
