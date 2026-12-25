#!/bin/sh
# Builds the file to upload to Google Play:
#
#   sh store/build.sh            the version as it is
#   sh store/build.sh 1.0.1      a new version; the build number goes up by one
#   sh store/build.sh --trial    only to see that it builds; Play refuses it
#
# It first checks what Play or your families would trip over.
set -e
cd "$(dirname "$0")/.."
trial=; [ "$1" = "--trial" ] && { trial=1; shift; }

if [ -z "$trial" ]; then
  bad=0
  need() { echo "  - $1"; bad=1; }
  echo "Checking..."
  [ -f android/key.properties ] || need "No signing key. Run: sh store/make_key.sh"
  [ -f server/project.json ] || need "Not connected to Firebase. Run: sh server/switch_on.sh YOUR_PROJECT_ID"
  grep -q "contactEmail = ''" lib/domain/privacy.dart && need "No contact email. Fill in contactEmail in lib/domain/privacy.dart"
  grep -q "policiesChecked = false" lib/domain/privacy.dart && need "Policies still say Draft. After a lawyer has checked them, set policiesChecked in lib/domain/privacy.dart"
  [ "$bad" = 0 ] || { echo "Finish these first (LAUNCH.md explains each one)."; exit 1; }
fi

if [ -n "$1" ]; then
  echo "$1" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+$' || { echo "A version looks like 1.0.1"; exit 1; }
  build=$(sed -n 's/^version: [0-9.]*+\([0-9]*\)$/\1/p' pubspec.yaml)
  perl -pi -e "s/^version: .*/version: $1+$((build + 1))/" pubspec.yaml
  perl -pi -e "s/^const appVersion = .*/const appVersion = '$1';/" lib/app/info.dart
fi
echo "Building $(sed -n 's/^version: //p' pubspec.yaml)..."

if [ -z "$trial" ]; then
  # The web copies of the policies must say the same as the app.
  WRITE=1 flutter test test/privacy_test.dart >/dev/null
fi
set --
[ -f server/project.json ] && set -- --dart-define-from-file=server/project.json
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols "$@"

out=build/app/outputs/bundle/release/app-release.aab
studio="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin"
[ -d "$studio" ] && PATH="$studio:$PATH"
who=$(keytool -printcert -jarfile "$out" 2>/dev/null | sed -n 's/^Owner: //p' | head -1)
echo
echo "Made $out ($(du -h "$out" | cut -f1 | tr -d ' ')), signed by: $who"
case "$who" in *Debug*) echo "This one is signed for trying only. Google Play refuses it.";; esac
