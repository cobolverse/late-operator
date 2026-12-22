#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# The GitHub Pages site: the page, the program, the story and cobgl.
#
#   scripts/build-site.sh      writes build/site
#
# Run scripts/build-wasm.sh first. Needs a cobgl checkout (COBGL=dir,
# default ../cobgl).
set -euo pipefail
cd "$(dirname "$0")/.."
COBGL=${COBGL:-../cobgl}
if [ ! -f "$COBGL/src/cobgl.js" ]; then
  echo "build-site: no cobgl in $COBGL. Clone"
  echo "https://github.com/cobolverse/cobgl there, or set COBGL."
  exit 2
fi
if [ ! -f build/late-operator.wasm ] || [ ! -f build/CASE.dat ]; then
  echo "build-site: run make build and scripts/build-wasm.sh first"
  exit 2
fi
rm -rf build/site
mkdir -p build/site/vendor/cobgl
cp -r site/. build/site/
cp "$COBGL"/src/*.js build/site/vendor/cobgl/
cp build/late-operator.wasm build/CASE.dat build/site/
du -sh build/site
