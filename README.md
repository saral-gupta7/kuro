<p align="center">
  <img src="assets/icon.svg" width="104" alt="Kuro icon" />
</p>

<h1 align="center">Kuro</h1>

<p align="center">
  A fast video player for the Mac that you can edit with, worked with Vim’s keys.<br />
  Free, and written in <a href="https://github.com/anomalyco/blood">Blood</a>.
</p>

<p align="center">
  <a href="https://kuro.srlgpta.xyz/kuro-macos-arm64.dmg"><b>Download for Mac</b></a> ·
  <a href="https://kuro.srlgpta.xyz">Website</a> ·
  <a href="#keyboard-shortcuts">Keys</a> ·
  <a href="#build-from-source">Build it</a>
</p>

<p align="center">
  <a href="https://kuro.srlgpta.xyz"><img src="design/header.webp" width="1000" alt="A film playing: a girl and her dog look out over a mountain valley" /></a>
</p>

## Contents

- [Features](#features)
- [Install](#install)
- [Getting started](#getting-started)
- [Keyboard shortcuts](#keyboard-shortcuts)
- [Commands](#commands)
- [Formats](#formats)
- [Memory](#memory)
- [Privacy and your files](#privacy-and-your-files)
- [Configuration](#configuration)
- [Uninstall](#uninstall)
- [Build from source](#build-from-source)
- [Credits](#credits)

## Features

- **Play nearly anything.** MP4, MOV, MKV, WebM, AVI and more, in HDR as well. A film opens as large as the screen.
- **Cut by scene.** Kuro finds the scenes. `dd` takes one out, `u` brings it back.
- **Go picture by picture.** One picture at a time, or any step up to ten minutes.
- **Any speed.** From 0.05× to 100×, and voices keep their pitch.
- **Colour.** Exposure, contrast, saturation, warmth and filters, with before and after side by side.
- **Take out silences.** `:g/silence/d` removes every pause. `:g/word/d` removes the lines with a word in them.
- **Words.** Load, search, move, save or burn in subtitles, and copy the text you see in a picture.
- **Export.** Choose format, quality, size, codec and sound, or name a size and have it made to fit.
- **Only the sound.** MP3, AAC, Opus, OGG, WAV, AIFF, FLAC or ALAC, with the quality, sample rate and channels you choose.
- **Frames as pictures.** Any number of them spread over the film, one every few seconds, or all of them, as PNG or JPG.
- **Find your films.** Home shows the folders with films in them. `/` lists the films in the one you are in.
- **Tiles or compact.** `c` turns the library into a compact list, with a large picture of the film and its facts beside it.
- **Make it yours.** 29 themes, a calm mode, a window of glass, and `:map` for any key.

<table>
  <tr>
    <td><img src="design/screens/edit.jpg" alt="Editing, with a scene selected in the strip" /></td>
    <td><img src="design/screens/colour.jpg" alt="Sliders and filters beside the film" /></td>
  </tr>
  <tr>
    <td><img src="design/screens/precise.jpg" alt="Going through a film one picture at a time" /></td>
    <td><img src="design/screens/speed.jpg" alt="The dial for the speed" /></td>
  </tr>
  <tr>
    <td colspan="2"><img src="design/screens/compact.jpg" alt="The compact library: a list of films, with the chosen one beside it" /></td>
  </tr>
</table>

## Install

You need a Mac with Apple silicon and macOS 15 or later. There is no version for Intel Macs, Windows or Linux.

1. Download [kuro-macos-arm64.dmg](https://kuro.srlgpta.xyz/kuro-macos-arm64.dmg) (15 MB). Installed, it takes 26 MB.
2. Open it and drag **Kuro** into **Applications**.
3. Open Kuro. The first time, macOS will block it.

Kuro is **not signed with an Apple Developer certificate and has not been notarised by Apple**, so macOS asks you to decide. To allow it:

1. Close the warning.
2. Open **System Settings**, then **Privacy & Security**.
3. Scroll down to the message about Kuro and click **Open Anyway**.

Apple describes the same steps in [Safely open apps on your Mac](https://support.apple.com/en-us/102445).

### Updates

When a newer Kuro is out, a small note says so, once for each version. **Update** fetches the newest one and puts it in place, and **Restart** opens it. `:update` looks at any time, as does `kuro --update` in a terminal. To hear nothing of new versions, turn off **Tell me of a newer Kuro** in Settings.

## Getting started

1. Kuro opens on **Home**. Choose a folder, or type a name or a path.
2. `Space` plays and pauses, `h` and `l` go back and on, `f` makes the window small and large again, and `F` gives the film the whole screen.
3. `v` starts editing, `K` is for colour, `t` goes picture by picture, `gs` opens the dial for the speed.
4. `gx` exports the film, only its sound, or frames of it. `Tab` goes from one to the next. It always makes a new file.
5. `?` shows every key, and `:` everything there is to do.

You don’t have to know Vim, and the main actions have buttons too.

To open films from a terminal, turn on **Command line tool** in Settings (`⌘,`):

```sh
kuro                 # the folder you are in
kuro ~/Movies        # another folder
kuro film.mkv        # a film
```

## Keyboard shortcuts

These are the ones to begin with. `?` in Kuro has them all, and so does [the website](https://kuro.srlgpta.xyz/keys).

<details open>
<summary><b>Watching</b></summary>

| Key | Action |
|---|---|
| `Space` | Play, or rest |
| `h` `l` | Five seconds back, or on |
| `H` `L` | One picture back, or on |
| `w` `b` | The next scene, the one before |
| `j` `k` | Softer, louder |
| `<` `>` | Slower, faster |
| `gs` `g=` | The dial for the speed; normal speed and back |
| `gg` `G` `50%` | The beginning, the end, halfway |
| `f` `F` `m` | Fill the screen, full screen, mute |
| `/` | The films in this folder |
| `g/` | Search what is said |
| `S` `A` | Subtitles, sound tracks |
| `s` `yit` | Save this picture, copy the words in it |
| `gh` or `⇧⌘H` | Home |
| `⌘.` `⌘G` | Calm: only the film, and the bars when the pointer is at the lower edge. Glass |

</details>

<details>
<summary><b>The library</b></summary>

| Key | Action |
|---|---|
| `c` | Tiles, or a compact list with the film beside it |
| `h` `j` `k` `l` | Go through the films. In the list `l` opens one |
| `Enter` | Play it, or join those that are chosen |
| `x` `a` | Choose it, choose all |
| `O` | Sort |
| `r` `d` | Rename, move to the Bin |
| `s` | Two that are chosen, side by side |

</details>

<details>
<summary><b>Picture by picture</b> (<code>t</code> starts and stops)</summary>

| Key | Action |
|---|---|
| `h` `l` | One step. `H` and `L` are ten |
| `k` `j` | Smaller steps, down to one picture, or larger |
| `120G` | Picture 120 |
| `i` `o` | Where a stretch begins, and ends |
| `d` `y` `c` | Cut it, copy it, make a file of it |

</details>

<details>
<summary><b>Changing a film</b></summary>

| Key | Action |
|---|---|
| `v` | Edit: move the selection with `h` `l`, make it longer or shorter with `w` `b` |
| `dd` | Cut this scene |
| `d` `w` | Cut to the next scene, or any other way |
| `u` `⌃R` `.` | Undo, redo, the same again |
| `K` | Colour: `j` `k` choose a slider, `h` `l` move it |
| `!` | Filters |
| `\` | Before and after |
| `r` `gm` | Turn, mirror |
| `=` | Level the sound |
| `gy` `gp` | Carry colours and shape to another film |
| `qa` `q` `@a` | Record keys, stop, play them |

</details>

## Commands

| Command | What it does |
|---|---|
| `:w film.mp4 <25M` | Export at once, made to fit a size. Also `720p`, `30fps`, `silent` |
| `:gif` | Make a GIF |
| `:sound` | Export only the sound, with everything to choose from |
| `:audio name.mp3` | Save the sound at once. The ending says the format |
| `:frames 12` | Twelve frames as pictures. Also `5s` for one every five seconds, and `all` |
| `:trim 0:10 0:20` | Keep only a stretch |
| `:g/silence/d` | Take out every silence |
| `:sub file` | Load subtitles. `:w burn` puts them into the picture |
| `:vs file` | Compare with another film |
| `:argdo w .mp4` | Do it to all the films that are chosen |
| `:compact` | The library as a list, or as tiles |
| `:theme` | Change the colours |
| `:update` | Look for a newer Kuro |

## Formats

| | Formats |
|---|---|
| **Play** | MP4, MOV, MKV, WebM, AVI, WMV, FLV, MPEG, TS, MXF, OGV and 3GP, with H.264, HEVC, VP9, AV1 or ProRes inside, and sound files |
| **Subtitles** | SRT, VTT, ASS and SSA, beside the film or inside it |
| **Export** | MP4, MOV, MKV and GIF, with H.264 or HEVC |
| **Export, only the sound** | MP3, AAC, Opus, OGG, WAV, AIFF, FLAC and ALAC |
| **Export, frames** | PNG and JPG |

## Memory

What each app keeps in memory while a film fills the screen:

| Film | Kuro | mpv |
|---|---|---|
| 1080p H.264 | 113 MB | 153 MB |
| 2K VP9 | 97 MB | 107 MB |
| 4K HDR | 268 MB | 381 MB |

Medians of three runs on an M2 Pro with 16 GB, December 2026: Kuro 0.3.0 against mpv 0.42 with hardware decoding. The app takes 26 MB on disk.

## Privacy and your files

- **It goes online for one thing.** It asks GitHub whether there is a newer Kuro, when it starts and every six hours, and downloads that version if you press **Update**. Nothing about you or your films is sent. **Tell me of a newer Kuro** in Settings turns the asking off. There is no account and no analytics, and FFmpeg is built without its networking.
- **Films are never changed.** Cuts, colours and speed are a list of changes until you export, and an export never writes over a file that is there.
- **Deleting moves a film to the Bin**, where you can restore it.
- **It looks for films** in Movies, Downloads, Desktop and Documents. macOS asks you first, and **Look for films** in Settings turns it off.

Kuro keeps its settings, the folders you opened, and where you were in each film with its changes in `~/.local/state/kuro`. It is not sandboxed, and nobody independent has audited it.

Kuro asks through macOS’s own `curl`, and has no networking code of its own. To check that, run this. It should print nothing:

```sh
cd /Applications/Kuro.app/Contents
nm -u MacOS/kuro MacOS/ffmpeg Frameworks/libfilm.dylib | grep -iE "socket|getaddrinfo|URLSession|CFNetwork|nw_"
```

## Configuration

Settings are under `⌘,` and themes under `⌘T`. If you prefer a file, Kuro runs the commands in `~/.config/kuro/kurorc` when it starts, one on each line:

```
" Lines that start with a quotation mark are comments
set step 10
theme arrakis
map X :2:00<cr>
```

## Uninstall

Turn off **Command line tool** in Settings if you use it, then move Kuro to the Bin. To remove its data as well:

```sh
rm -r ~/.local/state/kuro    # settings, and the changes to your films that you haven't exported
rm -r ~/.config/kuro         # only if you made a configuration file
```

## Build from source

You need a Mac with Apple silicon, Xcode’s command line tools, Python 3, `ninja`, `nasm` and `pkg-config`, and [Blood](https://github.com/anomalyco/blood). Version 0.5.0 was built with Blood 0.0.23.

```sh
scripts/ffmpeg.sh      # once: fetches FFmpeg and dav1d, and builds the slim library Kuro uses
blood test core        # and reel, app
scripts/mac.sh         # makes dist/Kuro.app and dist/kuro-macos-arm64.dmg
scripts/smoke.sh       # uses the finished app on films of every kind, and checks what comes out
```

| Folder | Contents |
|---|---|
| `core/` | What Kuro knows: keys, cuts, colours, exports |
| `reel/` | Playing films, with FFmpeg and the Mac’s own decoder, screen and speakers |
| `app/` | The window and everything drawn in it |
| `assets/` | Icon, typefaces and theme paintings |
| `scripts/` | Build scripts |
| `web/` | The website: plain files, with no build |

## Credits

The film in the pictures and on the website is [Spring](https://studio.blender.org/films/spring/) by Blender Studio, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), shortened, recoloured and shown inside Kuro.

Kuro uses [FFmpeg](https://ffmpeg.org) under the LGPL 2.1, as a library of its own inside the app, and [dav1d](https://code.videolan.org/videolan/dav1d) under the BSD licence. [Geist](https://vercel.com/font) and [Newsreader](https://github.com/productiontype/Newsreader) are under the SIL Open Font License. Their licences are in `Kuro.app/Contents/Resources/licences`.
