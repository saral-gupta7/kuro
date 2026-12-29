#!/usr/bin/env bash
# Builds Kuro for macOS: dist/Kuro.app and dist/kuro-macos-arm64.dmg. scripts/ffmpeg.sh comes first, once.
#   scripts/mac.sh [version]
set -euo pipefail
cd "$(dirname "$0")/.."
version="${1:-$(sed -n 's/^pub const VERSION: str = "\(.*\)"$/\1/p' app/main.blood)}"
[ -n "$version" ] || { echo "no VERSION in app/main.blood"; exit 1; }
export MACOSX_DEPLOYMENT_TARGET=15.0
blood="$HOME/.blood/bin/blood"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
mkdir -p dist

"$blood" build kuroapp.main --opt=s -o "$work/kuro"
[ -f assets/kuro.icns ] || scripts/icon.sh

app="$work/dmg/Kuro.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Frameworks" "$app/Contents/Resources/licences"
cp "$work/kuro" reel/vendor/bin/ffmpeg "$app/Contents/MacOS/"
cp reel/vendor/lib/libfilm.dylib "$app/Contents/Frameworks/"
strip -x "$app/Contents/MacOS/kuro"
# Both programs look for the library inside the app.
film="@executable_path/../Frameworks/libfilm.dylib"
install_name_tool -id "$film" "$app/Contents/Frameworks/libfilm.dylib"
for p in kuro ffmpeg; do install_name_tool -change "$PWD/reel/vendor/lib/libfilm.dylib" "$film" "$app/Contents/MacOS/$p"; done
# FFmpeg remembers the folder it was built in. Slashes of the same length go there, so nobody's name is shipped.
here="$PWD" perl -pi -e 's/\Q$ENV{here}\E/"\/" x length($ENV{here})/ge' "$app/Contents/MacOS/ffmpeg" "$app/Contents/Frameworks/libfilm.dylib"
cp assets/kuro.icns "$app/Contents/Resources/kuro.icns"
install -m 755 assets/kuro "$app/Contents/Resources/kuro"
cp -R assets/art "$app/Contents/Resources/art"
mkdir "$app/Contents/Resources/fonts"
cp assets/fonts/*.ttf "$app/Contents/Resources/fonts/"
cp assets/fonts/Geist-OFL.txt "$app/Contents/Resources/licences/Geist.txt"
cp assets/fonts/Newsreader-OFL.txt "$app/Contents/Resources/licences/Newsreader.txt"
# FFmpeg is under the LGPL, dav1d under the BSD licence. What they were built from and how is in scripts/ffmpeg.sh.
cp vendor/build/ffmpeg-*/COPYING.LGPLv2.1 "$app/Contents/Resources/licences/FFmpeg.txt"
cp vendor/build/dav1d-*/COPYING "$app/Contents/Resources/licences/dav1d.txt"
# For saving sound: LAME under the LGPL, Opus, Ogg and Vorbis under BSD licences.
cp vendor/build/lame-*/COPYING "$app/Contents/Resources/licences/LAME.txt"
cp vendor/build/opus-*/COPYING "$app/Contents/Resources/licences/Opus.txt"
cp vendor/build/libvorbis-*/COPYING "$app/Contents/Resources/licences/Vorbis.txt"
cp vendor/build/libogg-*/COPYING "$app/Contents/Resources/licences/Ogg.txt"
cp scripts/ffmpeg.sh "$app/Contents/Resources/licences/how-ffmpeg-was-built.sh"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleDisplayName</key><string>Kuro</string>
  <key>CFBundleDocumentTypes</key>
  <array>
    <dict>
      <key>CFBundleTypeName</key><string>Film</string>
      <key>CFBundleTypeRole</key><string>Editor</string>
      <key>LSHandlerRank</key><string>Alternate</string>
      <key>LSItemContentTypes</key>
      <array><string>public.movie</string><string>public.audio</string><string>public.folder</string><string>org.matroska.mkv</string><string>org.webmproject.webm</string></array>
    </dict>
    <dict>
      <key>CFBundleTypeName</key><string>Film</string>
      <key>CFBundleTypeRole</key><string>Editor</string>
      <key>LSHandlerRank</key><string>Alternate</string>
      <key>CFBundleTypeExtensions</key>
      <array><string>mkv</string><string>webm</string><string>avi</string><string>wmv</string><string>flv</string><string>ts</string><string>m2ts</string><string>mts</string><string>mpg</string><string>mpeg</string><string>vob</string><string>ogv</string><string>3gp</string><string>mxf</string><string>opus</string><string>flac</string></array>
    </dict>
  </array>
  <key>CFBundleExecutable</key><string>kuro</string>
  <key>CFBundleIconFile</key><string>kuro</string>
  <key>CFBundleIdentifier</key><string>xyz.srlgpta.kuro</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>Kuro</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>$version</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.video</string>
  <key>LSEnvironment</key><dict><key>MallocLargeCache</key><string>0</string></dict>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSDesktopFolderUsageDescription</key><string>Kuro looks here for films.</string>
  <key>NSDocumentsFolderUsageDescription</key><string>Kuro looks here for films.</string>
  <key>NSDownloadsFolderUsageDescription</key><string>Kuro looks here for films.</string>
  <key>NSRemovableVolumesUsageDescription</key><string>Kuro looks here for films.</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
plutil -lint -s "$app/Contents/Info.plist"
codesign --force --sign "${SIGN_ID:--}" "$app/Contents/Frameworks/libfilm.dylib"
codesign --force --sign "${SIGN_ID:--}" "$app/Contents/MacOS/ffmpeg"
# Without a certificate a signature stands for one build only, and the Mac would ask about Movies and Desktop anew after
# every update. This says that all of them are the same app.
codesign --force --sign "${SIGN_ID:--}" -r='designated => identifier "xyz.srlgpta.kuro"' "$app"
codesign --verify --deep --strict "$app"
rm -rf dist/Kuro.app
cp -R "$app" dist/Kuro.app
ln -s /Applications "$work/dmg/Applications"
hdiutil create -quiet -ov -volname Kuro -srcfolder "$work/dmg" -format UDZO dist/kuro-macos-arm64.dmg
command ls -l dist
