#!/bin/zsh
set -eu
cd "${0:A:h}"
out="${1:-$PWD/..}"
out="${out:A}"
# Build into a fresh staging bundle so resources removed from Backgrounds never linger.
stage=$(mktemp -d "${TMPDIR:-/tmp}/reverberation-build-XXXXXX")
trap 'rm -rf "$stage"' EXIT
app="$stage/잔향.app"
dir="$app/Contents"
mkdir -p "$dir/MacOS" "$dir/Resources/Scenes" "$dir/Resources/en.lproj" "$dir/Resources/ko.lproj"
cp Backgrounds/*/*.png Backgrounds/*/*.jpg(N) Backgrounds/*/*.mp4(N) Backgrounds/*/*.m4a Backgrounds/surf.m4a Source/Summer.icns "$dir/Resources/"
cp Source/en.lproj/InfoPlist.strings "$dir/Resources/en.lproj/"
cp Source/ko.lproj/InfoPlist.strings "$dir/Resources/ko.lproj/"
for file in Backgrounds/*/scene.json; do
    cp "$file" "$dir/Resources/Scenes/${file:h:t}.json"
done
cat > "$dir/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.asimov.reverberation</string>
<key>CFBundleIconFile</key><string>Summer.icns</string>
<key>CFBundleName</key><string>Janhyang</string>
<key>CFBundleDisplayName</key><string>Janhyang</string>
<key>CFBundleDevelopmentRegion</key><string>en</string>
<key>CFBundleLocalizations</key>
<array>
<string>en</string>
<string>ko</string>
</array>
<key>CFBundleExecutable</key><string>Janhyang</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>3</string>
<key>CFBundleShortVersionString</key><string>0.1.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
if [[ -n "${BUILD_NUMBER:-}" ]]; then
    [[ "$BUILD_NUMBER" == <1-> ]] || { echo "Invalid BUILD_NUMBER" >&2; exit 1; }
    plutil -replace CFBundleVersion -string "$BUILD_NUMBER" "$dir/Info.plist"
fi
swiftc -module-cache-path "${TMPDIR:-/tmp}/reverberation-modules" -O Source/main.swift Source/L10n.swift Source/Scene.swift Source/Flight.swift Source/Theme.swift Source/Video.swift Source/Weather.swift Source/Atmosphere.swift -o "$dir/MacOS/Janhyang"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
"$dir/MacOS/Janhyang" --validate-scenes
rm -rf "$out/잔향.app" "$out/잔향.zip"
ditto "$app" "$out/잔향.app"
ditto -c -k --norsrc --keepParent "$out/잔향.app" "$out/잔향.zip"
echo "$out/잔향.app"
echo "$out/잔향.zip"
