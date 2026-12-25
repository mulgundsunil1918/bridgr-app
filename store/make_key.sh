#!/bin/sh
# Makes the key that proves an update to Bridgr really comes from you, and
# tells the build where to find it. Run it once:
#
#   sh store/make_key.sh
#
# You choose the password. It is typed here and kept only on this computer, in
# android/key.properties, which git ignores.
set -e
cd "$(dirname "$0")/.."
key="$HOME/bridgr-upload.jks"
if [ -e "$key" ] || [ -e android/key.properties ]; then
  echo "There is a key already ($key or android/key.properties). Nothing was changed."
  exit 1
fi
studio="/Applications/Android Studio.app/Contents/jbr/Contents/Home/bin"
[ -d "$studio" ] && PATH="$studio:$PATH"
command -v keytool >/dev/null || { echo "Install Android Studio first."; exit 1; }

ask() { stty -echo; printf '%s' "$1"; read -r REPLY; stty echo; printf '\n'; }
trap 'stty echo 2>/dev/null || true' EXIT
ask "Choose a password (at least 8 characters): "; pass="$REPLY"
[ "${#pass}" -ge 8 ] || { echo "Too short. Nothing was made."; exit 1; }
case "$pass" in *\\*) echo "Please leave out the \\ sign. Nothing was made."; exit 1;; esac
ask "Type it once more: "
[ "$pass" = "$REPLY" ] || { echo "They differ. Nothing was made."; exit 1; }

BRIDGR_PASS="$pass" keytool -genkeypair -keystore "$key" -storetype PKCS12 -alias upload \
  -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Bridgr" \
  -storepass:env BRIDGR_PASS -keypass:env BRIDGR_PASS
chmod 600 "$key"
( umask 077
  printf 'storeFile=%s\nstorePassword=%s\nkeyAlias=upload\nkeyPassword=%s\n' "$key" "$pass" "$pass" \
    > android/key.properties )

echo
echo "Made $key"
echo "Now copy that file and its password somewhere safe, such as a password manager."
echo "If you lose them, only Google support can let you update the app."
