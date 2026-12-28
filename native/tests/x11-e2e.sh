#!/usr/bin/env bash
# Black-box interaction against the built application, not the Scheme scene harness.
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
binary="${1:?engine-native binary required}"
output="${2:?artifact directory required}"
mkdir -p "$output"
output="$(realpath "$output")"
if [[ "${3:-}" != --inside ]]; then
  exec xvfb-run -a -s '-screen 0 1600x1000x24 -nolisten tcp' \
    bash "$0" "$(realpath "$binary")" "$output" --inside
fi

export TZ=UTC LC_ALL=C.UTF-8
work="$(mktemp -d)"
pid=
window=
scenario=launch
cleanup() {
  local status=$?
  if ((status != 0)); then
    printf 'FAIL native X11 E2E: %s\n' "$scenario" >&2
    if [[ -n "$window" ]]; then import -window "$window" "$output/failure.png" || true; fi
    if [[ -f "$output/app.log" ]]; then tail -60 "$output/app.log" >&2; fi
  fi
  if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; wait "$pid" 2>/dev/null || true; fi
  rm -rf -- "$work"
}
trap cleanup EXIT

export XDG_RUNTIME_DIR="$work/runtime" XDG_CONFIG_HOME="$work/config" XDG_DATA_HOME="$work/data"
export XDG_STATE_HOME="$work/state"
mkdir -m 700 "$XDG_RUNTIME_DIR"
mkdir "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_STATE_HOME" "$work/vault"
vault="$work/vault"

retry() {
  local tries
  for ((tries=0; tries<90; tries++)); do
    if "$@"; then return 0; fi
    if [[ -n "$pid" ]] && ! kill -0 "$pid" 2>/dev/null; then return 1; fi
    sleep 0.1
  done
  printf 'Timed out waiting in %s: %s\n' "$scenario" "$*" >&2
  return 1
}
launch() {
  if [[ -n "$pid" ]]; then kill "$pid"; wait "$pid" || true; fi
  window=
  "$binary" "$vault" >> "$output/app.log" 2>&1 &
  pid=$!
  find_window() {
    window="$(xdotool search --onlyvisible --name '^Crafactory Engine$' 2>/dev/null | head -1)"
    [[ -n "$window" ]]
  }
  retry find_window
  xdotool windowfocus --sync "$window"
  xdotool sleep 0.7
}
click() { xdotool mousemove --window "$window" "$1" "$2" click 1 sleep 0.24; }
key() { xdotool key --clearmodifiers --delay 35 "$@" sleep 0.15; }
type() { xdotool type --clearmodifiers --delay 32 -- "$1"; }
snapshot() { import -window "$window" "$output/$1.png"; }
equals() { cmp -s -- "$1" "$2"; }
present() { rg -q -F -- "$2" "$1" 2>/dev/null; }
pass() { printf 'PASS native X11 E2E: %s\n' "$scenario"; }

scenario='empty Vault: New, Inbox and Today focus and save without overwriting'
launch
click 108 57
type 'new capture directly'
key ctrl+s
retry present "$vault/Untitled.md" 'new capture directly'
click 154 57
type 'inbox capture directly'
key ctrl+s
retry present "$vault/Inbox.md" 'inbox capture directly'
cp -- "$vault/Inbox.md" "$work/inbox.expected"
click 154 57
retry equals "$work/inbox.expected" "$vault/Inbox.md"
click 204 57
type 'today capture directly'
key ctrl+s
today="$vault/$(date +%F).md"
retry present "$today" 'today capture directly'
cp -- "$today" "$work/today.expected"
click 204 57
retry equals "$work/today.expected" "$today"
pass

scenario='Live/Source: exact YAML, cross-mode undo and external reload'
mkdir "$work/editor-vault"
vault="$work/editor-vault"
printf '\357\273\277---\r\nstatus: active # keep\r\npriority: 1\r\ntags: [plants, field/spring]\r\n---\r\n# Sample\r\n\r\nFirst line\r\n\r\nLast line' > "$vault/00 Edit.md"
cp -- "$vault/00 Edit.md" "$work/editor.before"
cp -- "$work/editor.before" "$work/editor.after"
printf '!' >> "$work/editor.after"
launch
click 438 530
key ctrl+End
type '!'
key ctrl+s
retry equals "$work/editor.after" "$vault/00 Edit.md"
click 940 102
click 451 238
key ctrl+z ctrl+s
retry equals "$work/editor.before" "$vault/00 Edit.md"
cp -- "$work/editor.before" "$work/editor.external"
printf ' from external writer' >> "$work/editor.external"
cp -- "$work/editor.external" "$vault/00 Edit.md"
xdotool sleep 2.4
click 450 246
key ctrl+End
type '!'
key ctrl+s
printf '!' >> "$work/editor.external"
retry equals "$work/editor.external" "$vault/00 Edit.md"
snapshot live-source
pass

scenario='source save conflict: external bytes survive and a recovery copy can be restored'
cp -- "$work/editor.external" "$work/editor.recovered"
printf '?' >> "$work/editor.recovered"
cp -- "$work/editor.external" "$work/editor.other-writer"
printf ' [next external revision]' >> "$work/editor.other-writer"
type '?'
cp -- "$work/editor.other-writer" "$vault/00 Edit.md"
key ctrl+s
recovery_matches() {
  local record
  for record in "$XDG_STATE_HOME"/crafactory-engine/draft-*; do
    [[ -f "$record" ]] && tail -n +2 -- "$record" | cmp -s -- "$work/editor.recovered" - && return 0
  done
  return 1
}
retry recovery_matches
equals "$work/editor.other-writer" "$vault/00 Edit.md"
launch
click 968 24
snapshot recovery-drafts
click 557 371
retry equals "$work/editor.recovered" "$vault/Recovered.md"
equals "$work/editor.other-writer" "$vault/00 Edit.md"
pass

scenario='Live wrap: English, Chinese and long URL across native window resize'
mkdir "$work/wrap-vault"
vault="$work/wrap-vault"
cp -- "$root/native/tests/fixtures/editor/Wrapping.md" "$vault/Wrapping.md"
cp -- "$vault/Wrapping.md" "$work/wrap.before"
cp -- "$work/wrap.before" "$work/wrap.after"
printf '!' >> "$work/wrap.after"
launch
# Close the tall property panel without touching the actual front matter.
click 395 175
click 531 467
key ctrl+End
xdotool windowsize --sync "$window" 850 720 sleep 0.45
type '!'
key ctrl+s
retry equals "$work/wrap.after" "$vault/Wrapping.md"
snapshot live-wrap-compact
key ctrl+z ctrl+s
retry equals "$work/wrap.before" "$vault/Wrapping.md"
pass

scenario='Live table: edit a grid cell, save and undo exact source bytes'
mkdir "$work/table-vault"
vault="$work/table-vault"
cp -- "$root/native/tests/fixtures/tables/Field notes.md" "$vault/Field notes.md"
cp -- "$vault/Field notes.md" "$work/table.before"
sed 's/玉兰 | 3 | Riverside/玉兰 | 7 | Riverside/' "$work/table.before" > "$work/table.after"
launch
snapshot live-table-before
click 813 465
key ctrl+a
type 7
key ctrl+s
retry equals "$work/table.after" "$vault/Field notes.md"
snapshot live-table-edited
key ctrl+z ctrl+s
retry equals "$work/table.before" "$vault/Field notes.md"
pass

scenario='Base: invalid value, single-cell save, exact undo'
mkdir "$work/workspace-vault"
vault="$work/workspace-vault"
cp -a -- "$root/native/tests/fixtures/vault/." "$vault/"
cp -a -- "$root/native/tests/fixtures/dataview/." "$vault/"
property="$vault/Projects/Archive.md"
cp -- "$property" "$work/base.before"
sed 's/^priority: 1$/priority: 9/' "$work/base.before" > "$work/base.after"
launch
click 23 149
click 759 446
type x
key Return
equals "$work/base.before" "$property"
key Escape
click 759 446
type 9
snapshot base-inline
key Return
retry equals "$work/base.after" "$property"
click 1246 253
retry equals "$work/base.before" "$property"
pass

scenario='Canvas: dark compact window, in-card keyboard save, cancel and undo'
board="$vault/Boards/Research map.canvas"
cp -- "$board" "$work/canvas.before"
sed 's/"text":"Northstar research brief"/"text":"Northstar research brief8"/' "$work/canvas.before" > "$work/canvas.after"
click 23 189
click 23 732
click 143 91
xdotool windowsize --sync "$window" 600 720 sleep 0.45
click 347 376
key Return
type 7
key Escape
equals "$work/canvas.before" "$board"
click 347 376
key Return
type 8
snapshot canvas-inline-dark-compact
key ctrl+Return
retry equals "$work/canvas.after" "$board"
click 494 99
retry equals "$work/canvas.before" "$board"
pass

scenario='Dataview: compound source in Reading opens the matching note'
mkdir -p "$work/query-vault/Selected" "$work/query-vault/Excluded"
vault="$work/query-vault"
printf '# Query\n\n```dataview\nTABLE rank\nFROM "Selected" AND #field OR #special\nSORT rank DESC\n```\n' > "$vault/00 Query.md"
printf '%s\n' '---' 'rank: 10' 'tags: [field/spring]' '---' '' 'Expected target' > "$vault/Selected/Match.md"
printf '%s\n' '---' 'rank: 99' 'tags: [field/spring]' '---' '' 'Excluded target' > "$vault/Excluded/Other.md"
cp -- "$vault/Selected/Match.md" "$work/query.before"
cp -- "$vault/Excluded/Other.md" "$work/query.other"
launch
click 998 102
snapshot dataview-reading
click 402 296
click 895 102
click 410 516
key ctrl+End
type '!'
key ctrl+s
cp -- "$work/query.before" "$work/query.after"
printf '!' >> "$work/query.after"
retry equals "$work/query.after" "$vault/Selected/Match.md"
equals "$work/query.other" "$vault/Excluded/Other.md"
pass

scenario='Base keyboard: reject, correct, advance, reverse, undo, cancel and reopen'
vault="$work/workspace-vault"
archive="$vault/Projects/Archive.md"
backfill="$vault/Projects/Backfill.md"
cp -- "$archive" "$work/nav-archive.raw"
# Include BOM, CRLF, a YAML comment and no trailing newline in the byte checks.
{ printf '\357\273\277'; sed -z 's/\n$//; s/priority: 1/priority: 1 # keep/; s/\n/\r\n/g' "$work/nav-archive.raw"; } > "$work/nav-archive.before"
cp -- "$work/nav-archive.before" "$archive"
cp -- "$backfill" "$work/nav-backfill.before"
sed 's/^priority: 1 /priority: 9 /' "$work/nav-archive.before" > "$work/nav-archive.number"
sed 's/^due: 2027-01-08/due: 2027-02-08/' "$work/nav-archive.number" > "$work/nav-archive.date"
sed 's/^status: ready$/status: "queued"/' "$work/nav-backfill.before" > "$work/nav-backfill.after"
launch
click 23 149
click 759 446
type x9
key Tab
equals "$work/nav-archive.before" "$archive"
snapshot base-keyboard-invalid-light
# The rejected input and caret are still in priority. Remove only the x.
key Home Delete Tab
retry equals "$work/nav-archive.number" "$archive"
type 2027-02-08
key Tab
retry equals "$work/nav-archive.date" "$archive"
# Skip Archive's missing tags and land on the next row's status.
type queued
key shift+Tab
retry equals "$work/nav-backfill.after" "$backfill"
snapshot base-keyboard-light
type 2027-03-08
key Escape
equals "$work/nav-archive.date" "$archive"
click 1246 253
retry equals "$work/nav-backfill.before" "$backfill"
launch
click 23 149
click 759 446
key Tab
type 2027-03-08
key Tab Escape
sed 's/^due: 2027-02-08/due: 2027-03-08/' "$work/nav-archive.date" > "$work/nav-archive.reopened"
retry equals "$work/nav-archive.reopened" "$archive"
click 1246 253
equals "$work/nav-archive.date" "$archive"
equals "$work/nav-backfill.before" "$backfill"
pass

scenario='Base keyboard: external conflict retains draft, in place at 600x720'
click 23 732
click 759 446
type 7
snapshot base-keyboard-dark
xdotool windowsize --sync "$window" 600 720 sleep 0.45
cp -- "$work/nav-archive.date" "$work/nav-archive.external"
printf '\r\nExternal writer' >> "$work/nav-archive.external"
cp -- "$work/nav-archive.external" "$archive"
key Tab
equals "$work/nav-archive.external" "$archive"
snapshot base-keyboard-conflict-dark-600x720
# Restore the original baseline and retry without retyping the draft.
cp -- "$work/nav-archive.date" "$archive"
key Tab
sed 's/^priority: 9 /priority: 7 /' "$work/nav-archive.date" > "$work/nav-archive.retry"
retry equals "$work/nav-archive.retry" "$archive"
key Escape
equals "$work/nav-backfill.before" "$backfill"
pass

scenario='Base keyboard: page boundary, in both directions'
mkdir "$work/page-vault" "$work/page-expected"
vault="$work/page-vault"
for n in {01..17}; do
  printf '%s\n' '---' 'priority: 1 # keep' '---' "Unchanged body $n" > "$vault/Note $n.md"
  cp -- "$vault/Note $n.md" "$work/page-expected/"
done
sed -i 's/^priority: 1 /priority: 41 /' "$work/page-expected/Note 17.md"
sed -i 's/^priority: 1 /priority: 42 /' "$work/page-expected/Note 16.md"
launch
click 23 149
click 991 378
for _ in {1..16}; do key Tab; done
type 41
key shift+Tab
retry equals "$work/page-expected/Note 17.md" "$vault/Note 17.md"
snapshot base-keyboard-previous-page
type 42
key Tab Tab
retry equals "$work/page-expected/Note 16.md" "$vault/Note 16.md"
diff -qr -- "$work/page-expected" "$vault"
pass

scenario='Base keyboard entry preserves the open note Source undo history'
vault="$work/editor-vault"
note="$vault/00 Edit.md"
cp -- "$work/editor.before" "$note"
cp -- "$note" "$work/nav-source.body"
printf '!' >> "$work/nav-source.body"
sed 's/^status: active/status: "review"/' "$work/nav-source.body" > "$work/nav-source.saved"
launch
click 940 102
click 451 238
key ctrl+End
type '!'
key ctrl+s
retry equals "$work/nav-source.body" "$note"
click 23 149
# From Refresh, tab through the five filter toggles to the grid.
click 1317 253
key Tab Tab Tab Tab Tab Tab Return
type review
key Tab Escape
retry equals "$work/nav-source.saved" "$note"
click 100 24
click 940 102
click 451 238
key ctrl+z ctrl+s
retry equals "$work/nav-source.body" "$note"
key ctrl+z ctrl+s
retry equals "$work/editor.before" "$note"
pass

scenario='Engine icon returns from Base to the editable Vault'
mkdir "$work/brand-vault"
vault="$work/brand-vault"
note="$vault/00 Brand.md"
printf 'Original brand fixture' > "$note"
printf 'Original brand fixture!' > "$work/brand.saved"
launch
click 23 149
click 22 22
snapshot engine-brand-light
click 441 220
key ctrl+End
type '!'
key ctrl+s
retry equals "$work/brand.saved" "$note"
click 23 732
snapshot engine-brand-dark
pass

scenario='Saved Base definition: named views, exact source jump and reopen'
mkdir "$work/defined-base"
vault="$work/defined-base"
printf 'First source' > "$vault/A.md"
printf '\357\273\277Second source' > "$vault/B.md"
printf '\357\273\277Second source!' > "$work/definition-expected.saved"
cp -- "$vault/A.md" "$work/definition-expected.a"
cp -- "$vault/B.md" "$work/definition-expected.b"
printf '\357\273\277views:\r\n- type: table\r\n  name: First\r\n  limit: 1\r\n- type: table\r\n  name: All notes\r\n  order:\r\n  - file.name\r\n  - note.status' > "$vault/Projects.base"
cp -- "$vault/Projects.base" "$work/definition-expected.base"
open_definition() {
  click 23 149
  click 109 92
  click 112 209
}
launch
open_definition
snapshot saved-base-first-view
# The second named view shows B.md, which is not offered by the first view's limit.
click 202 161
snapshot saved-base-all-notes
click 84 292
click 449 220
key ctrl+End
type '!'
key ctrl+s
retry equals "$work/definition-expected.saved" "$vault/B.md"
equals "$work/definition-expected.a" "$vault/A.md"
equals "$work/definition-expected.base" "$vault/Projects.base"
key ctrl+z ctrl+s
retry equals "$work/definition-expected.b" "$vault/B.md"
launch
open_definition
click 85 261
click 449 220
key ctrl+End
type '!'
key ctrl+s
printf 'First source!' > "$work/definition-expected.reopened"
retry equals "$work/definition-expected.reopened" "$vault/A.md"
equals "$work/definition-expected.b" "$vault/B.md"
equals "$work/definition-expected.base" "$vault/Projects.base"
# An external unsupported filter must not silently expose a navigable results table.
click 23 149
xdotool windowsize --sync "$window" 600 720 sleep 0.45
click 23 632
snapshot saved-base-dark-600x720
printf 'filters: "priority == 2"\r\nviews:\r\n- type: table\r\n  name: Changed externally' > "$work/definition-expected.external"
cp -- "$work/definition-expected.external" "$vault/Projects.base"
click 283 99
snapshot saved-base-unsupported-dark-600x720
click 85 261
click 449 220
key ctrl+End
type 'x'
key ctrl+s
equals "$work/definition-expected.reopened" "$vault/A.md"
equals "$work/definition-expected.b" "$vault/B.md"
equals "$work/definition-expected.external" "$vault/Projects.base"
pass

printf 'Native X11 E2E completed with a real built process and isolated fixtures.\n'
