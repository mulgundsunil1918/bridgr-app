#!/bin/sh
# Starts the local emulators, runs the shared-data and privacy tests, stops.
# Needs: firebase CLI and Java 21 or newer. Touches no real project.
set -e
cd "$(dirname "$0")/.."
studio="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
if [ -z "$JAVA_HOME" ] && [ -d "$studio" ]; then
  export JAVA_HOME="$studio"; export PATH="$JAVA_HOME/bin:$PATH"
fi
firebase emulators:exec --project demo-bridgr --config server/firebase.json \
  "cd '$PWD' && flutter test --no-pub -j 1 ${*:-test/live}"
