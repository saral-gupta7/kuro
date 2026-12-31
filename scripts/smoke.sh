#!/usr/bin/env bash
# Uses the finished app the way a person would, on films of every kind, without a window: opens, edits, exports, and
# checks what came out. Tests run on a build of their own, so a fault in how the app was packed only shows here.
#   scripts/smoke.sh [Kuro.app or the .dmg]
set -uo pipefail
cd "$(dirname "$0")/.."
what="${1:-dist/kuro-macos-arm64.dmg}"
work="$(cd "$(mktemp -d)" && pwd -P)"
trap 'hdiutil detach -quiet "$work/dmg" 2>/dev/null; rm -rf "$work"' EXIT
if [[ "$what" == *.dmg ]]; then
  mkdir "$work/dmg"
  hdiutil attach -quiet -nobrowse -readonly -mountpoint "$work/dmg" "$what" || exit 1
  what="$work/dmg/Kuro.app"
fi
app="$what/Contents/MacOS/kuro" ff="$what/Contents/MacOS/ffmpeg"
export XDG_STATE_HOME="$work/state" XDG_CONFIG_HOME="$work/config"
[ -f out/films/talk.mkv ] || scripts/fixtures.sh || exit 1
p="$work/films"; mkdir -p "$p"; cp out/films/* "$p/"; mkdir "$work/other"; cp out/films/talk.mkv "$work/other/"
(cd "$p" && shasum *) > "$work/before"
bad=0
good() { echo "ok    $1"; }
fail() { echo "FAIL  $1  $2"; bad=1; }
run() { rm -f "$work/shot.png"; perl -e 'alarm 60; exec @ARGV' "$app" "$@" --shot "$work/shot.png" >"$work/said" 2>&1 && [ -s "$work/shot.png" ]; }
try() { local n="$1"; shift; if run "$@"; then good "$n"; else fail "$n" "$(head -c 400 "$work/said")"; fi; }
# makes NAME FILM KEYS OUTPUT PATTERN: the new file has to be there, whole, and as asked for.
makes() {
  run "$p/$2" --keys "$3"
  local got; got="$("$ff" -hide_banner -i "$p/$4" 2>&1 | grep -E 'Duration|Stream')"
  if [ -s "$p/$4" ] && [[ "$got" =~ $5 ]] && "$ff" -v error -i "$p/$4" -f null - 2>"$work/err" && [ ! -s "$work/err" ]; then good "$1"; else fail "$1" "$got $(head -c 300 "$work/err" 2>/dev/null)"; fi
  rm -f "$p/$4"
}

"$app" --version || exit 1
[ "$(ls "$what/Contents/Resources/art" | grep -c jpg)" = 29 ] && [ "$(ls "$what/Contents/Resources/fonts" | grep -c ttf)" = 5 ] && good "paintings and letters are packed" || fail "paintings and letters are packed" ""
for f in "$p"/*.*; do case "$f" in *.txt|*.srt) ;; *) try "open ${f##*/}" "$f" --keys 'll' ;; esac; done
try "the folder as tiles" "$p"
try "search and sort" "$p" --keys $'/mkv\tO'
try "two side by side" "$p" --keys 'xlxs'
for t in kuro arrakis railway hollow construct; do try "theme $t" "$p/talk.mkv" --theme "$t" --keys 'v'; done
try "home" --keys ''
try "a folder by its path" --keys "$p~"
try "the themes" "$p/talk.mkv" --keys ':theme~'
for k in t tjj3l t2Gi9God gs 'gs100~' 'gs0.05~' '9>' v K : '?' S A i ! - 'g/shepherd~' '/' 'gx' 'gh' f F gm m ':' ':glass~' 'www' 'dd' 'zi'; do try "keys $k" "$p/talk.mkv" --keys "$k"; done

makes "copied as it is"      h264.mp4   ':w a.mp4~'                 a.mp4   'h264.*1280x720'
makes "trimmed"              h264.mp4   ':2~d$:w b.mp4~'            b.mp4   '00:00:02\.0'
makes "a hole cut out"       h264.mp4   ':1~d:3~:w c.mp4~'          c.mp4   '00:00:04\.0'
makes "under 1 MB"           h264.mp4   ':w d.mp4 <1M~'             d.mp4   'h264'
makes "square and turned"    h264.mp4   ':crop 1:1~r:w e.mp4~'      e.mp4   '720x720'
makes "smaller, slower, mute" h264.mp4  ':w f.mp4 360p 15fps silent~' f.mp4 '640x360.*15 fps'
makes "HDR stays HDR"        hdr10.mkv  ':w g.mp4 720p~'            g.mp4   'yuv420p10le.*smpte2084'
makes "words burnt in"       talk.mkv   'S:w h.mp4 burn~'           h.mp4   'h264'
makes "a GIF"                scenes.mp4 ':w i.gif~'                 i.gif   'gif'
for k in mp3 m4a opus ogg wav aiff flac; do makes "only the sound, .$k" talk.mkv ":w j.$k~" "j.$k" 'Audio'; done
makes "sound from six channels"  surround.mkv ':w s.opus~'       s.opus  'opus.*stereo'
makes "MP3 from the card"    h264.mp4   ':sound~jljl~'              h264.mp3 'mp3.*44100.*192 kb'
makes "ALAC from the card"   h264.mp4   ':sound~h~'                 h264.m4a 'alac'
# frames NAME FILM KEYS FOLDER HOW-MANY KIND SIZE: the folder has to hold that many pictures, each different.
frames() {
  run "$p/$2" --keys "$3"
  local n; n="$(ls "$p/$4" 2>/dev/null | grep -c "\.$6$")"
  if [ "$n" = "$5" ] && [ "$(cat "$p/$4"/* | wc -c)" -gt 1000 ] && [[ "$("$ff" -hide_banner -i "$p/$4/$(ls "$p/$4" | head -1)" 2>&1)" =~ $7 ]] && [ "$(cd "$p/$4" && shasum * | cut -c1-40 | sort -u | wc -l | tr -d ' ')" = "$5" ]; then good "$1"; else fail "$1" "$n: $(ls "$p" | tr '\n' ' ')"; fi
  rm -rf "$p/$4"
}
frames "twelve frames"        h264.mp4   ':frames~~'                 'h264 frames' 12 png 1280x720
frames "37 of them, as JPG"   h264.mp4   ':frames~j37jl~'            'h264 frames' 37 jpg 1280x720
frames "one a second"         vp9.webm   ':frames 1s~'               'vp9 frames'   6 png .
frames "every frame, cut and turned" h264.mp4 ':1~d$r:frames all~'   'h264 frames' 30 png 720x1280
frames "frames of HDR"        hdr10.mkv  ':frames 3~'                'hdr10 frames' 3 png .
makes "webm to mp4"          vp9.webm   ':w k.mp4~'                 k.mp4   'h264.*bt709'
makes "twice as fast"        h264.mp4   ':speed 2~:w l.mp4~'        l.mp4   '00:00:03\.0'
makes "exported from the card" h264.mp4 'gx~'                 'h264 copy.mp4' 'h264.*1280x720'
makes "with a filter"        h264.mp4   ':filter noir~:w m.mp4~'    m.mp4   'h264'

mkdir "$p/many"; cp "$p/h264.mp4" "$p/mpeg4.avi" "$p/many/"
run "$p/many" --keys 'a:argdo w .mov 360p~'
if [ -s "$p/many/h264.mov" ] && [ -s "$p/many/mpeg4.mov" ]; then good "many at once"; else fail "many at once" "$(ls "$p/many")"; fi
run "$p/many" --keys 'xlx~:w joined.mp4~'
[ -s "$p/many/joined.mp4" ] && good "joined" || fail "joined" "$(ls "$p/many")"
rm -rf "$p/many"
if (cd "$p" && shasum *) | diff - "$work/before" >"$work/diff"; then good "no film was touched, and nothing was left behind"; else fail "no film was touched" "$(cat "$work/diff")"; fi

# The command for terminals, through a link as the settings make one.
mkdir "$work/bin"
ln -s "$(cd "$what" && pwd)/Contents/Resources/kuro" "$work/bin/kuro"
says() { local got; got="$(HOME="$work" "$work/bin/kuro" "${@:3}" 2>&1)"; if [[ "$got" == *"$2"* ]]; then good "$1"; else fail "$1" "$got"; fi; }
says "kuro says its version" "$("$app" --version)" --version
says "kuro on nothing" "There is nothing at" "$work/gone"
HOME="$work" "$app" --hidden --for 14 "$p/h264.mp4" >/dev/null 2>&1 & open=$!
sleep 3
HOME="$work" "$work/bin/kuro" --hidden "$work/other/talk.mkv" || bad=1
wait $open 2>/dev/null
if grep -qs "^last $work/other" "$work/state/kuro/state"; then good "kuro hands a film to the window that is open"; else fail "kuro hands a film to the window that is open" "$(cat "$work/state/kuro/state" 2>&1)"; fi
exit $bad
