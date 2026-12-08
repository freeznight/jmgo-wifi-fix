#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build
javac --release 8 -d build src/WifiScanControl.java
"${D8:-d8}" --min-api 28 --output build build/WifiScanControl.class
