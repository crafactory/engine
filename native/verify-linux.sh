#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
mynpl="$(bash native/bootstrap-mynpl.sh)"
toolchain="${NPL_TOOLCHAIN:-$(dirname "$(dirname "$(command -v npl)")")}"
test -r "$toolchain/include/npl/npl.h"

mkdir -p native/build
output="$(mktemp -d "$root/native/build/verify.XXXXXXXX")"
export NPL_NATIVE_LINK=shared
export CMAKE_BUILD_PARALLEL_LEVEL="${CMAKE_BUILD_PARALLEL_LEVEL:-2}"
export NPL_NATIVE_PATH="$mynpl/lib/npl/native${NPL_NATIVE_PATH:+:$NPL_NATIVE_PATH}"
export LD_LIBRARY_PATH="$toolchain/lib/npl${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export ENGINE_NATIVE_TEST_TMP="$output"
if [[ -z "${XDG_RUNTIME_DIR:-}" ]]; then
  export XDG_RUNTIME_DIR="$output/xdg"
  mkdir -m 700 "$XDG_RUNTIME_DIR"
fi

"$mynpl/tools/fetch_wgpu_native.sh"

for package in vault-store knowledge-graph properties base-query dataview document article-renderer draw2d canvas; do
  npl --manifest "pkgs/$package/package.meta" --locked test
done
npl --manifest native/package.meta --locked test
test -s "$mynpl/lib/npl/native/libnpl_ui.so"
npl --manifest native/package.meta --locked build engine-native -o "$output/engine-native"
mkdir "$output/assets"
cp -- native/assets/crafactory-engine.{svg,png} "$output/assets/"
cmp -- native/assets/crafactory-engine.svg "$output/assets/crafactory-engine.svg"
cmp -- native/assets/crafactory-engine.png "$output/assets/crafactory-engine.png"
vault="$root/native/tests/fixtures/vault"
for theme in light dark compact map quick canvas canvas-dark base base-dark live live-dark; do
  "$output/engine-native" --headless "$theme" "$vault" "$output/vault-$theme.ppm"
  expected=3345616
  if [[ "$theme" == compact ]]; then expected=1836015; fi
  test "$(wc -c < "$output/vault-$theme.ppm")" -eq "$expected"
done
for theme in light dark; do
  "$output/engine-native" --headless "$theme" "$root/native/tests/fixtures/dataview" "$output/vault-dataview-$theme.ppm"
  test "$(wc -c < "$output/vault-dataview-$theme.ppm")" -eq 3345616
done
for theme in edit edit-dark; do
  "$output/engine-native" --headless "$theme" "$root/native/tests/fixtures/dataview" "$output/vault-$theme.ppm"
  test "$(wc -c < "$output/vault-$theme.ppm")" -eq 3345616
done
for theme in live live-dark live-compact; do
  "$output/engine-native" --headless "$theme" "$root/native/tests/fixtures/editor" "$output/vault-wrap-$theme.ppm"
  "$output/engine-native" --headless "$theme" "$root/native/tests/fixtures/tables" "$output/vault-table-$theme.ppm"
  expected=3345616
  if [[ "$theme" == live-compact ]]; then expected=1836015; fi
  test "$(wc -c < "$output/vault-wrap-$theme.ppm")" -eq "$expected"
  test "$(wc -c < "$output/vault-table-$theme.ppm")" -eq "$expected"
done
if "$output/engine-native" --headless light "$vault" "$vault/unsafe-output.ppm"; then
  echo 'Headless capture unexpectedly accepted an output inside the Vault.' >&2
  exit 1
fi
test ! -e "$vault/unsafe-output.ppm"
if [[ "${ENGINE_NATIVE_X11_E2E:-0}" == 1 ]]; then
  bash native/tests/x11-e2e.sh "$output/engine-native" "$output/x11"
fi
printf 'Native Vault verification artifacts: %s\n' "$output"
