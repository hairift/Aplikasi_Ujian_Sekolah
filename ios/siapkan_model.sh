#!/bin/sh
set -eu
cd "$(dirname "$0")"
tempdir=$(mktemp -d)
trap 'rm -rf "$tempdir"' EXIT
arsip="$tempdir/model.zip"
curl --fail --location --retry 3 --output "$arsip" https://github.com/d-date/google-mlkit-swiftpm/releases/download/9.0.3/GoogleMVFaceDetectorResources.bundle.zip
echo "a81acdd21b76228981f6332b0e7f2166e297528d756fb0099d98930d58eb51c3  $arsip" | shasum -a 256 -c -
unzip -qo "$arsip" -d "$tempdir"
bundle=$(find "$tempdir" -type d -name GoogleMVFaceDetectorResources.bundle | head -n 1)
test -n "$bundle"
ditto "$bundle" Runner/GoogleMVFaceDetectorResources.bundle
