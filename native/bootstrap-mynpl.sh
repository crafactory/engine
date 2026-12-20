#!/usr/bin/env bash
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
read -r revision < "$root/mynpl.rev"
if [[ ! "$revision" =~ ^([0-9a-f]{40}|[0-9a-f]{64})$ ]]; then
  echo 'native/mynpl.rev must contain a full Git commit ID' >&2
  exit 1
fi

mkdir -p "$root/.deps"
checkout="$root/.deps/mynpl"
if [[ ! -e "$checkout" ]]; then
  stage="$(mktemp -d "$root/.deps/mynpl.XXXXXXXX")"
  trap 'rm -rf -- "$stage"' EXIT
  object_format=sha1
  [[ ${#revision} != 64 ]] || object_format=sha256
  git -C "$stage" init --quiet --object-format="$object_format"
  git -C "$stage" fetch --quiet --depth=1 https://github.com/npl-lang/mynpl.git "$revision"
  git -C "$stage" -c advice.detachedHead=false checkout --quiet --detach FETCH_HEAD
  mv -T -- "$stage" "$checkout"
fi

if [[ "$(git -C "$checkout" rev-parse --show-toplevel)" != "$checkout" ||
      "$(git -C "$checkout" rev-parse HEAD)" != "$revision" ]] ||
   ! git -C "$checkout" diff --quiet HEAD --; then
  echo 'mynpl checkout differs from the pin; move native/.deps/mynpl aside and rerun.' >&2
  exit 1
fi
printf '%s\n' "$checkout"
