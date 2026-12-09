#!/usr/bin/env bash
# Ad-hoc sign the macOS bundle `cargo packager` made and rebuild the
# disk image around the signed copy.
#
#   ci/sign-mac.sh [<dir>]
#
# <dir> holds `Paladin.app` and the one `.dmg` (default
# `target/release`). cargo-packager leaves the bundle with only the
# linker's signature on its executable: nothing seals the Info.plist or
# the resources, `codesign --verify` fails, and a downloaded copy is
# refused by macOS as "damaged", with no way to open it. With an ad-hoc
# signature over the bundle, macOS instead says it cannot check the app,
# and System Settings > Privacy & Security offers "Open Anyway".
#
# The packager's own `signing-identity` is not used for this: it always
# signs with the hardened runtime, which needs entitlements for the
# engine's JIT, and it makes the image before anything else can sign
# the bundle. So the image is made again here with `hdiutil`: the app
# and a link to /Applications, without the packager's window layout.
set -euo pipefail

dir=${1:-target/release}
app="$dir/Paladin.app"
if [ ! -d "$app" ]; then
  echo "no $app; run cargo packager first" >&2
  exit 1
fi
count=$(find "$dir" -maxdepth 1 -name '*.dmg' | wc -l | tr -d ' ')
if [ "$count" != 1 ]; then
  echo "expected one .dmg in $dir, found $count" >&2
  exit 1
fi
dmg=$(find "$dir" -maxdepth 1 -name '*.dmg')

codesign --force --deep --sign - "$app"
codesign --verify --deep --strict "$app"

stage="$dir/dmg-stage"
if [ -e "$stage" ]; then
  echo "$stage is in the way; remove it" >&2
  exit 1
fi
mkdir "$stage"
ditto "$app" "$stage/Paladin.app"
ln -s /Applications "$stage/Applications"
hdiutil create -volname Paladin -srcfolder "$stage" -ov -format UDZO "$dmg"
rm -r "$stage"

# The copy inside the image is the one a user installs: check it too.
mount="$dir/dmg-check"
mkdir "$mount"
hdiutil attach -nobrowse -readonly -mountpoint "$mount" "$dmg" > /dev/null
status=0
codesign --verify --deep --strict "$mount/Paladin.app" || status=$?
hdiutil detach "$mount" > /dev/null
rmdir "$mount"
exit "$status"
