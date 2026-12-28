# Kuro

A video player and editor for the Mac, worked with Vim keys. Written in [Blood](https://github.com/anomalyco/blood);
FFmpeg reads the files, and the Mac's own decoder, screen and speakers do the rest.

`?` shows every key, `:` everything there is to do. Films are never changed: `:w name.mp4` makes a new one.

- Home (`gh`, `⇧⌘H`, or `-` in a folder) shows the folders that have films in them. Type a name, or a path.
- A film opens as large as the screen. `f` makes the window small again, and large; the green button is the Mac's own
  full screen.
- `/` lists the films in the folder. `g/` searches what is said.
- `gx` exports, with everything to choose from: format, quality, size, pictures a second, codec, sound.
- `gs` opens the dial for the speed, 0.05× to 100×. `<` `>` do it without the dial, `g=` goes to normal and back.
- `t` is Precise: `h l` go by one picture, `j k` choose the step. `120G` is picture 120, `i` and `o` mark a stretch.
- `v` edits, `K` is for the colours, `m` is quiet, `F` mirrors.
- `⌘G` makes the window of glass, `⌘.` is calm: the bars go when nothing is touched. `:theme` shows the themes.

    scripts/ffmpeg.sh     builds the slim FFmpeg, once: one library for the player and the exporter
    scripts/mac.sh        makes dist/Kuro.app and the .dmg
    scripts/smoke.sh      uses the finished app on films of every kind and checks what comes out
    blood test core       and reel, app

`core` is what Kuro knows (keys, cuts, colours, exports), `reel` plays films, `app` is the window, `web` the page about it.
Settings and own keys go into `~/.config/kuro/kurorc`: `set step 10`, `map X :2:00<cr>`.

The pictures in `design/screens` show *Spring* by Blender Studio, CC BY 4.0.
