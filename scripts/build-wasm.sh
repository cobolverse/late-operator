#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# The COBOL, as WebAssembly: cobol2rust, then rustc for wasm32-wasip1.
#
#   scripts/build-wasm.sh      writes build/late-operator.wasm
#
# Needs a cobol2rust checkout (COBOL2RUST=dir, default ../cobol2rust), the
# cobfront it parses with (its tools/get-cobfront.sh builds one), and
# rustup target add wasm32-wasip1.
set -euo pipefail
cd "$(dirname "$0")/.."
COBOL2RUST=${COBOL2RUST:-../cobol2rust}
if [ ! -f "$COBOL2RUST/cobol2rust.py" ]; then
  echo "build-wasm: no cobol2rust in $COBOL2RUST. Clone"
  echo "https://github.com/cobolverse/cobol2rust there, or set COBOL2RUST."
  exit 2
fi
mkdir -p build
python3 "$COBOL2RUST/cobol2rust.py" src/app/LATEOP.cbl src/lib/CASERULE.cbl \
  --backend machine --entry LATEOP -I src/copy -o build/lateop.rs

# cobol2rust runs the program on a thread with a big stack, and a browser's
# wasm32-wasip1 has no threads. Nothing here recurses: run it directly.
python3 - <<'PY'
import pathlib, re, sys
p = pathlib.Path("build/lateop.rs")
text, n = re.subn(
    r"let child = std::thread::Builder::new\(\)\s*\.stack_size\([^)]*\)\s*"
    r"\.spawn\(\|\| \{(.*?)\}\)\s*\.unwrap\(\);\s*let _ = child\.join\(\);",
    r"{\1}", p.read_text(), flags=re.S)
if n != 1:
    sys.exit("build-wasm: cobol2rust's main() has changed; update this script")
p.write_text(text)
PY
rustc -C opt-level=s -C lto=fat -C panic=abort -C strip=symbols \
  --cap-lints allow --target wasm32-wasip1 \
  build/lateop.rs -o build/late-operator.wasm
ls -l build/late-operator.wasm
