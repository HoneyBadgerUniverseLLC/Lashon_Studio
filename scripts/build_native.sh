#!/usr/bin/env bash
# Build the optional native PEG engine and copy it next to the Python package.
#
#   scripts/build_native.sh            # release build
#   LASHON_MACOS_SDKROOT=/path/to/compatible.sdk scripts/build_native.sh
#       # opt-in Rust Mach-O linker for affected Apple linker/SDK combinations
#
# Requires a Rust toolchain (cargo) and a C linker. The resulting extension is
# optional: lashon works without it.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
crate="$root/crates/lashon-core"
target="$root/src/lashon/parser"

# On macOS hosts whose Apple linker emits an unaligned LINKEDIT string
# table, use the Rust toolchain's Mach-O linker with a compatible SDK.
# The SDK is caller-selected; do not change the system Xcode selection.
if [[ -n "${LASHON_MACOS_SDKROOT:-}" ]]; then
  [[ "$(uname -s)" == Darwin && -d "$LASHON_MACOS_SDKROOT" ]] || {
    echo "error: LASHON_MACOS_SDKROOT requires an installed macOS SDK" >&2
    exit 1
  }
  host="$(rustc -vV | sed -n 's/^host: //p')"
  lld="$(rustc --print sysroot)/lib/rustlib/$host/bin/rust-lld"
  [[ -x "$lld" ]] || { echo "error: Rust Mach-O linker not found" >&2; exit 1; }
  linker_dir="$(mktemp -d)"
  trap 'rm -f "$linker_dir/ld64.lld"; rmdir "$linker_dir"' EXIT
  ln -s "$lld" "$linker_dir/ld64.lld"
  SDKROOT="$LASHON_MACOS_SDKROOT" cargo rustc --locked --release \
    --manifest-path "$crate/Cargo.toml" --features python -- \
    -C "link-arg=-fuse-ld=$linker_dir/ld64.lld"
else
  cargo build --locked --release --manifest-path "$crate/Cargo.toml" --features python
fi

case "$(uname -s)" in
  Darwin) suffix=dylib ;;
  *) suffix=so ;;
esac
target_dir="$(cargo metadata --locked --no-deps --format-version 1 \
  --manifest-path "$crate/Cargo.toml" | \
  "${PYO3_PYTHON:-python3}" -c 'import json, sys; print(json.load(sys.stdin)["target_directory"])')"
so="$target_dir/release/liblashon_core.$suffix"
if [[ ! -f "$so" ]]; then
  echo "error: build produced no shared library" >&2
  exit 1
fi
cp "$so" "$target/lashon_native.so"
# Require the exact optimized artifact to load; the optional Python fallback
# must not mask a broken native build.
"${PYO3_PYTHON:-python3}" - "$target/lashon_native.so" <<'PY_NATIVE'
import importlib.util
import sys

spec = importlib.util.spec_from_file_location("lashon_native", sys.argv[1])
if spec is None or spec.loader is None:
    raise RuntimeError("Could not load native extension")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
print("Optimized native import:", module.version())
PY_NATIVE
echo "installed $(basename "$so") -> $target/lashon_native.so"
