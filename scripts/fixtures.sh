#!/bin/bash
# Makes the small films the tests play, in out/films. Needs a full FFmpeg (brew install ffmpeg).
set -euo pipefail
d="$(cd "$(dirname "$0")/.." && pwd)/out/films"
mkdir -p "$d"; cd "$d"
ff() { ffmpeg -nostdin -hide_banner -loglevel error -y "$@"; }
# Every picture of `steps` is as light as its number says: 30 + 2 * n, for 96 pictures; the sound beeps once a second.
steps="color=c=black:s=320x180:r=24:d=4,format=yuv420p,geq=lum='30+2*N':cb=128:cr=128"
[ -f steps.mp4 ] || ff -f lavfi -i "$steps" -f lavfi -i "sine=f=440:b=2:r=48000:d=4" -c:v libx264 -g 48 -bf 2 -crf 12 -c:a aac -shortest steps.mp4
bars="testsrc2=s=1280x720:r=30:d=6"
tone="sine=f=330:r=48000:d=6"
[ -f h264.mp4 ] || ff -f lavfi -i "$bars" -f lavfi -i "$tone" -c:v libx264 -pix_fmt yuv420p -c:a aac h264.mp4
[ -f hevc10.mkv ] || ff -f lavfi -i "$bars" -f lavfi -i "$tone" -c:v libx265 -x265-params log-level=error -pix_fmt yuv420p10le -c:a flac hevc10.mkv
[ -f hdr10.mkv ] || ff -f lavfi -i "$bars" -f lavfi -i "$tone" -vf "scale=3840:2160,format=yuv420p10le,setparams=color_primaries=bt2020:color_trc=smpte2084:colorspace=bt2020nc" -c:v hevc_videotoolbox -profile:v main10 -b:v 20M -c:a ac3 hdr10.mkv
[ -f hlg.mp4 ] || ff -f lavfi -i "$bars" -vf "format=yuv420p10le,setparams=color_primaries=bt2020:color_trc=arib-std-b67:colorspace=bt2020nc" -c:v hevc_videotoolbox -profile:v main10 -tag:v hvc1 -b:v 8M hlg.mp4
[ -f vp9.webm ] || ff -f lavfi -i "$bars" -f lavfi -i "$tone" -c:v libvpx-vp9 -cpu-used 8 -pix_fmt yuv420p -c:a libopus vp9.webm
[ -f av1.mp4 ] || ff -f lavfi -i "$bars" -f lavfi -i "$tone" -c:v libsvtav1 -preset 12 -pix_fmt yuv420p10le -c:a aac av1.mp4
[ -f prores.mov ] || ff -f lavfi -i "$bars" -f lavfi -i "$tone" -c:v prores_ks -profile:v 3 -c:a pcm_s16le prores.mov
[ -f mpeg4.avi ] || ff -f lavfi -i "$bars" -f lavfi -i "$tone" -c:v mpeg4 -c:a libmp3lame mpeg4.avi
[ -f wmv.wmv ] || ff -f lavfi -i "$bars" -f lavfi -i "$tone" -c:v wmv2 -c:a wmav2 wmv.wmv
[ -f mpeg2.ts ] || ff -f lavfi -i "$bars" -f lavfi -i "$tone" -c:v mpeg2video -c:a mp2 mpeg2.ts
[ -f flv.flv ] || ff -f lavfi -i "$bars" -f lavfi -i "sine=f=330:r=44100:d=6" -c:v flv1 -c:a libmp3lame flv.flv
[ -f turned.mp4 ] || ff -display_rotation 270 -i h264.mp4 -c copy turned.mp4
[ -f surround.mkv ] || ff -f lavfi -i "$bars" -f lavfi -i "$tone" -filter_complex "[1]pan=5.1|FL=c0|FR=0*c0|FC=0*c0|LFE=0*c0|BL=0*c0|BR=0*c0[a]" -map 0:v -map "[a]" -c:v libx264 -c:a ac3 surround.mkv
[ -f song.mp3 ] || ff -f lavfi -i "$tone" -c:a libmp3lame song.mp3
# Two seconds loud, two still, two loud; with subtitles in two languages and chapters.
if [ ! -f talk.mkv ]; then
  printf '1\n00:00:00,500 --> 00:00:01,800\nThe shepherd wakes.\n\n2\n00:00:04,100 --> 00:00:05,500\nAnd <i>winter</i> ends.\n' > en.srt
  printf '1\n00:00:00,500 --> 00:00:01,800\nDer Hirte erwacht.\n' > de.srt
  printf ';FFMETADATA1\ntitle=Talk\n[CHAPTER]\nTIMEBASE=1/1000\nSTART=0\nEND=4000\ntitle=Night\n[CHAPTER]\nTIMEBASE=1/1000\nSTART=4000\nEND=6000\ntitle=Morning\n' > ch.txt
  ff -f lavfi -i "$bars" -f lavfi -i "sine=f=330:r=48000:d=6,volume='if(between(t,2,4),0,1)':eval=frame" -i en.srt -i de.srt -i ch.txt \
    -map 0 -map 1 -map 2 -map 3 -map_metadata 4 -map_chapters 4 -metadata:s:s:0 language=eng -metadata:s:s:1 language=ger -c:v libx264 -pix_fmt yuv420p -c:a aac -c:s srt talk.mkv
fi
# Three scenes of two seconds.
[ -f scenes.mp4 ] || ff -f lavfi -i "color=c=red:s=640x360:r=25:d=2" -f lavfi -i "color=c=green:s=640x360:r=25:d=2" -f lavfi -i "color=c=blue:s=640x360:r=25:d=2" -f lavfi -i "$tone" \
  -filter_complex "[0][1][2]concat=n=3[v]" -map "[v]" -map 3:a -c:v libx264 -g 250 -pix_fmt yuv420p -c:a aac scenes.mp4
# Four minutes with a whole picture every two seconds, for very high speeds.
far="testsrc2=s=1280x720:r=24:d=240"
hum="sine=f=330:r=48000:d=240"
[ -f long.mp4 ] || ff -f lavfi -i "$far" -f lavfi -i "$hum" -c:v libx264 -preset ultrafast -g 48 -keyint_min 48 -crf 32 -pix_fmt yuv420p -c:a aac long.mp4
[ -f long.webm ] || ff -f lavfi -i "$far" -f lavfi -i "$hum" -c:v libvpx-vp9 -deadline realtime -cpu-used 8 -row-mt 1 -g 48 -keyint_min 48 -b:v 1M -pix_fmt yuv420p -c:a libopus long.webm
ls | wc -l
