#!/bin/bash
# Builds the slim FFmpeg that Kuro plays with, and the `ffmpeg` helper it exports with. Both use one library, libfilm.dylib.
# LGPL only, no network, no autodetected libraries. LAME, Opus and Vorbis are for saving the sound alone.
# It is built in vendor/ and lands in reel/vendor/.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
ff=9.1  ff_sum=1a4d394ae63d190a526cd052eb4415c156b5c5e2df37efab41a7de0b8fde2433
da=1.6.0 da_sum=5df52713ac44bb3465aa423ff6000974a783ff09d6b0bff4099488ea30bdc061
mp=4.1   mp_sum=9e429838b6f7d222c1c8b13aba22adf51a3dbb5e85ef835a1a9dc3d17967bb11
op=1.6.1 op_sum=6ffcb593207be92584df15b32466ed64bbec99109f007c82205f0194572411a1
og=1.3.6 og_sum=83e6704730683d004d20e21b8f7f55dcb3383cdf84c0daedf30bde175f774638
vo=1.3.7 vo_sum=b33cc4934322bcbf6efcbacf49e3ca01aadbea4114ec9589d1b1e9d20f72954b
export MACOSX_DEPLOYMENT_TARGET=14.0
out="$root/reel/vendor" src="$root/vendor/src" work="$root/vendor/build"
mkdir -p "$src" "$work"

# Fetches one archive, unless it is here, and checks it.
get() { # url file sum
  [ -f "$src/$2" ] || curl -fsSL -o "$src/$2" "$1"
  echo "$3  $src/$2" | shasum -a 256 -c - >/dev/null
}
get "https://ffmpeg.org/releases/ffmpeg-$ff.tar.xz" "ffmpeg-$ff.tar.xz" "$ff_sum"
get "https://code.videolan.org/videolan/dav1d/-/archive/$da/dav1d-$da.tar.bz2" "dav1d-$da.tar.bz2" "$da_sum"
get "https://downloads.sourceforge.net/project/lame/lame/$mp/lame-$mp.tar.gz" "lame-$mp.tar.gz" "$mp_sum"
get "https://ftp.osuosl.org/pub/xiph/releases/opus/opus-$op.tar.gz" "opus-$op.tar.gz" "$op_sum"
get "https://ftp.osuosl.org/pub/xiph/releases/ogg/libogg-$og.tar.gz" "libogg-$og.tar.gz" "$og_sum"
get "https://ftp.osuosl.org/pub/xiph/releases/vorbis/libvorbis-$vo.tar.xz" "libvorbis-$vo.tar.xz" "$vo_sum"
[ -d "$work/ffmpeg-$ff" ] || tar -xf "$src/ffmpeg-$ff.tar.xz" -C "$work"
[ -d "$work/dav1d-$da" ] || tar -xf "$src/dav1d-$da.tar.bz2" -C "$work"
# FFmpeg keeps tables for every picture, large ones, and fills them with zeros even when the Mac's chip decodes and
# nobody reads them. From calloc they are just as empty, but take no memory until somebody writes to them.
ref="$work/ffmpeg-$ff/libavutil/refstruct.c"
perl -0pi -e 's/    buf = av_malloc\(size \+ REFCOUNT_OFFSET\);\n/    int big = size >= 65536 && !(flags & AV_REFSTRUCT_FLAG_NO_ZEROING);\n    buf = big ? calloc(1, size + REFCOUNT_OFFSET) : av_malloc(size + REFCOUNT_OFFSET);\n/; s/    if \(!\(flags & AV_REFSTRUCT_FLAG_NO_ZEROING\)\)\n        memset/    if (!big && !(flags & AV_REFSTRUCT_FLAG_NO_ZEROING))\n        memset/' "$ref"
grep -q 'big ? calloc' "$ref"

if [ ! -f "$out/lib/libdav1d.a" ]; then
  meson="$(command -v meson || true)"
  if [ -z "$meson" ]; then
    python3 -m venv "$work/venv"
    "$work/venv/bin/pip" -q install meson
    meson="$work/venv/bin/meson"
  fi
  "$meson" setup "$work/dav1d-build" "$work/dav1d-$da" --prefix="$out" --libdir=lib \
    --default-library=static --buildtype=release -Denable_tools=false -Denable_tests=false
  ninja -C "$work/dav1d-build" install
fi

# Builds one of the encoders for sound, unless it is there.
sound() { # archive library options
  [ -f "$out/lib/$2" ] && return
  local dir="$work/${1%.tar.*}"
  [ -d "$dir" ] || tar -xf "$src/$1" -C "$work"
  # Vorbis still asks for something Apple's linker has forgotten.
  perl -pi -e 's/-force_cpusubtype_ALL//g' "$dir/configure"
  (cd "$dir" && PKG_CONFIG_PATH="$out/lib/pkgconfig" ./configure --prefix="$out" --disable-shared --enable-static "${@:3}" && make -j"$(sysctl -n hw.ncpu)" && make install)
}
sound "lame-$mp.tar.gz" libmp3lame.a --disable-frontend --disable-decoder
sound "opus-$op.tar.gz" libopus.a --disable-doc --disable-extra-programs
sound "libogg-$og.tar.gz" libogg.a
sound "libvorbis-$vo.tar.xz" libvorbis.a --disable-docs --disable-examples --disable-oggtest

cd "$work/ffmpeg-$ff"
export PKG_CONFIG_PATH="$out/lib/pkgconfig"
./configure --prefix="$out" --cc=clang --enable-static --disable-shared --disable-autodetect \
  --disable-doc --disable-debug --disable-network --disable-ffplay --disable-ffprobe \
  --disable-avdevice --enable-pthreads --enable-videotoolbox --enable-audiotoolbox \
  --enable-zlib --enable-bzlib --enable-iconv --extra-libs=-liconv --enable-libdav1d --enable-libmp3lame --enable-libopus --enable-libvorbis --disable-decoder=libopus --extra-cflags="-I$out/include" --extra-ldflags="-L$out/lib" --pkg-config-flags=--static \
  --disable-filters --enable-filter=aevalsrc,aformat,alimiter,anull,apad,aresample,aselect,asetnsamples,asetpts,asplit,atempo,atrim,concat,crop,ebur128,format,fps,hflip,hwdownload,lut3d,null,overlay,pad,palettegen,paletteuse,rotate,scale,select,setparams,setpts,setsar,showinfo,silencedetect,split,transpose,trim,vflip,volume \
  --disable-encoders --disable-muxers --disable-protocols --disable-indevs --disable-outdevs \
  --enable-encoder=h264_videotoolbox,hevc_videotoolbox,prores_videotoolbox,prores_ks,aac,aac_at,alac,flac,libmp3lame,libopus,libvorbis,ac3,pcm_s16le,pcm_s24le,pcm_s16be,pcm_s24be,pcm_f32le,gif,png,mjpeg,rawvideo,wrapped_avframe,srt,subrip,ass,ssa,webvtt,mov_text \
  --enable-muxer=mp4,mov,ipod,matroska,webm,gif,adts,flac,ogg,opus,mp3,wav,aiff,srt,webvtt,ass,image2,image2pipe,null,rawvideo,concat,hash,framemd5,mpegts,ac3 \
  --enable-protocol=file,pipe,concat,data
make -j"$(sysctl -n hw.ncpu)"
make install
# One library for both programs. Only what they call can be seen from outside, so what neither needs is left out.
a="$out/lib" b="$out/bin"
frameworks=(-framework VideoToolbox -framework CoreFoundation -framework CoreMedia -framework CoreVideo -framework CoreServices -framework AudioToolbox -framework Security)
printf '%s\n' '_av_*' '_avcodec_*' '_avformat_*' '_avfilter_*' '_avio_*' '_avutil_*' '_avsubtitle_*' '_sws_*' '_swr_*' '_swscale_*' '_swresample_*' > "$work/seen"
clang -dynamiclib -o "$a/libfilm.dylib" -install_name "$a/libfilm.dylib" -exported_symbols_list "$work/seen" -Wl,-dead_strip \
  -Wl,-force_load,"$a/libavformat.a" -Wl,-force_load,"$a/libavcodec.a" -Wl,-force_load,"$a/libavfilter.a" \
  -Wl,-force_load,"$a/libavutil.a" -Wl,-force_load,"$a/libswscale.a" -Wl,-force_load,"$a/libswresample.a" "$a/libdav1d.a" \
  "$a/libmp3lame.a" "$a/libopus.a" "$a/libvorbisenc.a" "$a/libvorbis.a" "$a/libogg.a" \
  -lz -lbz2 -liconv "${frameworks[@]}"
strip -x "$a/libfilm.dylib"
clang -o "$b/ffmpeg" $(find fftools -name '*.o') -L"$a" -lfilm -lz -Wl,-dead_strip "${frameworks[@]}"
strip "$b/ffmpeg"
clang -I"$out/include" "$root/scripts/offsets.c" -o "$work/offsets"
"$work/offsets" > "$root/reel/offsets.blood"
echo done
