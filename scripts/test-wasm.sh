#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# The browser plays the WebAssembly build, so it must be the same game: type
# every tests/golden/NAME.keys into it, through the page's own host
# (site/host.js), and compare every screen with NAME.out, which GnuCOBOL's
# build must match too (make golden).
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2
mkdir -p build/golden
status=0
for keys in tests/golden/*.keys; do
  name=$(basename "${keys%.keys}")
  got=build/golden/$name.wasm.out
  if node tests/play.mjs build/late-operator.wasm build/CASE.dat < "$keys" > "$got" \
      && diff -u "tests/golden/$name.out" "$got" > "build/golden/$name.wasm.diff"; then
    echo "  PASS  wasm $name"
  else
    echo "  FAIL  wasm $name"
    head -40 "build/golden/$name.wasm.diff" | sed 's/^/        /'
    status=1
  fi
done
exit $status
