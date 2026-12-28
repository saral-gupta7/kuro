# Kuro

A video player and editor for the Mac, worked with Vim keys. Written in [Blood](https://github.com/anomalyco/blood);
FFmpeg reads the files, and the Mac's own decoder, screen and speakers do the rest.

`?` shows every key, `:` everything there is to do. Films are never changed: `:w name.mp4` makes a new one.

- `gs` opens the dial for the speed, 0.05× to 100×: type a number, or `h l` finely and `H L` coarsely. `<` `>` do it
  without the dial, `g=` goes to normal and back.
- `t` is Precise: `h l` go by one picture, `j k` choose the step, from a picture to ten minutes. `120G` is picture 120,
  `:0:01:05:12` a timecode, `i` and `o` mark a stretch to the picture.
- `:theme` shows the themes. All but Kuro's own come from Atelier, with their paintings.

    scripts/ffmpeg.sh     builds the slim FFmpeg, once
    scripts/mac.sh        makes dist/Kuro.app and the .dmg
    scripts/smoke.sh      uses the finished app on films of every kind and checks what comes out
    blood test core       and reel, app

`core` is what Kuro knows (keys, cuts, colours, exports), `reel` plays films, `app` is the window.
Settings and own keys go into `~/.config/kuro/kurorc`: `set step 10`, `map X :2:00<cr>`.

The pictures in `design/screens` show *Spring* by Blender Studio, CC BY 4.0.
