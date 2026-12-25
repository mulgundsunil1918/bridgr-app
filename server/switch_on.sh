#!/bin/sh
# Switches real accounts on, for a Firebase project you already made:
#
#   sh server/switch_on.sh YOUR_PROJECT_ID
#
# Before this: make the project at console.firebase.google.com (you accept
# Google's terms there), and sign in here once with `firebase login`.
# Safe to run again: anything already there is kept.
set -e
cd "$(dirname "$0")/.."
id="$1"
say() { printf '\n%s\n' "$1"; }
[ -n "$id" ] || { echo "Usage: sh server/switch_on.sh YOUR_PROJECT_ID"; exit 1; }
command -v firebase >/dev/null || { echo "Install the Firebase tool first: npm install -g firebase-tools"; exit 1; }

say "Checking $id..."
apps=$(firebase apps:list --project "$id" --json) || {
  echo "Cannot open $id. Check the name, and that 'firebase login' uses the right Google account."; exit 1; }

# Bridgr must not land in another app's project, where it would replace that
# app's access rules.
other=$(printf '%s' "$apps" | python3 -c '
import json, sys
for a in json.load(sys.stdin).get("result", []):
    if a.get("platform") == "WEB": ok = a.get("displayName") == "Bridgr"
    else: ok = (a.get("packageName") or a.get("bundleId") or a.get("namespace")) == "com.bridgr.bridgr"
    if not ok: print(a.get("displayName") or a.get("namespace") or a["appId"])')
if [ -n "$other" ]; then
  echo "$id already holds another app: $other"
  echo "Stopped. Nothing was changed. Make a new project just for Bridgr."
  exit 1
fi

echo "This will set up in $id:"
echo "  - a database in Mumbai (asia-south1). The place can never be changed"
echo "  - email and password sign-in"
echo "  - Bridgr's access rules"
echo "  - a web, an Android and an iPhone app"
echo "and write their public settings to server/project.json."
printf 'Type the project name again to go on: '
read -r again
[ "$again" = "$id" ] || { echo "Stopped. Nothing was changed."; exit 1; }

say "Database..."
if firebase firestore:databases:get "(default)" --project "$id" >/dev/null 2>&1; then
  echo "Already there."
else
  firebase firestore:databases:create "(default)" --location asia-south1 \
    --delete-protection ENABLED --project "$id"
fi

say "Sign-in and access rules..."
firebase deploy --only auth,firestore:rules --project "$id" --config server/firebase.json

app() { # PLATFORM [create options]: prints the app's ID, making it if needed
  plat="$1"; shift
  got=$(firebase apps:list "$plat" --project "$id" --json |
    python3 -c 'import json,sys; r=json.load(sys.stdin).get("result",[]); print(r[0]["appId"] if r else "")')
  if [ -z "$got" ]; then
    got=$(firebase apps:create "$plat" Bridgr "$@" --project "$id" --json |
      python3 -c 'import json,sys; print(json.load(sys.stdin)["result"]["appId"])')
  fi
  echo "$got"
}
say "Apps..."
web=$(app WEB)
android=$(app ANDROID --package-name com.bridgr.bridgr)
ios=$(app IOS --bundle-id com.bridgr.bridgr)

firebase apps:sdkconfig WEB "$web" --project "$id" --json |
  WEB="$web" ANDROID="$android" IOS="$ios" ID="$id" python3 -c '
import json, os, sys
c = json.load(sys.stdin)["result"]
c = c.get("sdkConfig") or json.loads(c["fileContents"][c["fileContents"].index("{"):c["fileContents"].rindex("}") + 1])
e = os.environ
kept = json.load(open("server/project.json")) if os.path.exists("server/project.json") else {}
json.dump({
    "BRIDGR_PROJECT": e["ID"],
    "BRIDGR_API_KEY": c["apiKey"],
    "BRIDGR_SENDER_ID": c["messagingSenderId"],
    "BRIDGR_APP_ID_WEB": e["WEB"],
    "BRIDGR_APP_ID_ANDROID": e["ANDROID"],
    "BRIDGR_APP_ID_IOS": e["IOS"],
    "BRIDGR_APP_CHECK": kept.get("BRIDGR_APP_CHECK", ""),
    "BRIDGR_WEB_PUSH": kept.get("BRIDGR_WEB_PUSH", ""),
    "BRIDGR_EMULATOR": "",
}, open("server/project.json", "w"), indent=2)
open("server/project.json", "a").write("\n")'

say "Done. server/project.json is written."
echo "What is left, by hand (LAUNCH.md, Parts 2 and 3, shows where to click):"
echo "  1. Console, Authentication, Settings, Authorised domains: add the site's address."
echo "  2. Commit server/project.json and push. Sign-in then appears on the live site."
echo "  3. Sign up in the app. In the console, Firestore, add admins/{that account's"
echo "     User UID} with a text field called name. That makes you the owner."
echo "  4. Invite everyone else from inside the app, under Team and roles."
echo "  5. Set a budget alert, daily backups and push messages."
