# Crafactory Engine native knowledge workspace

The NPL/mynpl workspace opens an existing Vault and starts in **Live**. Click
the note body to edit directly; **Source** edits the same buffer and **Reading**
is the full read-only renderer. The Live surface is an initial Markdown
subset, not full Live Preview parity. See the [product targets](../docs/PRODUCT-FEATURES.md)
and [acceptance cases](../docs/PRODUCT-ACCEPTANCE.md).

## Linux development

Install the current NPL SDK with `npl` on PATH (use `NPL_TOOLCHAIN` if
the SDK prefix is not the parent of its `bin` directory). Install Git, CMake,
Ninja, X11/FreeType/Fontconfig and FFmpeg/ALSA development libraries, unzip,
and a Vulkan driver. The current mynpl manifest declares the media libraries
at link time even for Engine's shared native build.
On Ubuntu, the [native workflow](../.github/workflows/native-vault.yml) lists the
packages used for verification.

From the Engine repository root:

```bash
bash native/verify-linux.sh
```

The script fetches the exact merged mynpl revision in `native/mynpl.rev`, builds
the UI library through the NPL package driver, runs locked tests for nine subpackages and the workspace,
builds `engine-native` and captures wide light, wide dark, compact light,
local map, quick-open, and light/dark frames for Canvas, Base, Dataview, Live and Source
with tracked fixture Vaults. It prints a unique
`native/build/verify.*` directory containing the binary, the frames and
byte-for-byte copies of the original [SVG](assets/crafactory-engine.svg) and
[PNG](assets/crafactory-engine.png). The app embeds the SVG mark in the
Explorer button; no asset directory, window manager or network is needed for
that button. There is no system launcher installer.

Native Vault CI also sets `ENGINE_NATIVE_X11_E2E=1`. Set it locally to run
the same black-box suite with Xvfb, xauth, xdotool, ImageMagick, and ripgrep.
The suite launches the built binary, sends actual X11 mouse and keyboard
events, uses isolated Vaults and application state, compares saved and
restored file bytes, and saves PNGs plus application logs under `x11/` in
the verification output directory. It does not replace the Scheme scene
regressions or validate a real system IME, GPU performance, or non-Linux platforms.

To start
the desktop app, run the printed binary with an optional Vault directory:

```bash
NPL_NATIVE_PATH="$PWD/native/.deps/mynpl/lib/npl/native" \
  native/build/verify.REPLACE_ME/engine-native native/tests/fixtures/vault
```

If needed, add the SDK's `lib/npl` directory to `LD_LIBRARY_PATH`. With no
argument, click **Open Vault** and enter a local directory in the dialog.
The Vault switcher at the bottom of the Explorer reopens or changes the Vault
without a persistent address field. There is no OS folder chooser yet.

## Explore a Vault

- **Explorer, Search and Reading trail:** Use the left rail to switch between
  the collapsible file tree, search and recently visited notes. Click a note
  to open a tab. Close a tab with its ×, or use the breadcrumb bar arrows to
  move back and forward through visits, including visited sections.
- **Open note:** The tab-bar button opens a bounded title/path picker. It
  suggests recent notes before typing and ranks exact titles, title prefixes,
  title matches and then path matches. In the input, use the arrows and Enter
  or click a result. It never needs a content scan.
- **Capture:** **New** reserves the next unused `Untitled*.md` in the Vault
  root. **Inbox** and **Today** open `Inbox.md` and the local calendar day's
  `YYYY-MM-DD.md`, creating an empty file only if absent. Click the body to
  type. There is no custom filename, directory, template or calendar yet.
- **Context:** The right pane shows headings, linked mentions and outgoing
  Wiki targets from the Vault itself. Click a heading to read that section
  with its descendants, or **Back to full note** to restore the complete note.
  **Local map** groups distinct one-hop neighbors by direction. Links in both
  directions share one node, and fragments on the same note do not add extra
  nodes. Click a neighbor to open and recenter on it; Back restores the
  previous note and map. It is not a full-Vault graph.
- **Path:** In the right pane, enter a target note title or Vault-relative
  path and choose **Find path**. It follows outgoing Wiki links from the
  current note, up to 8 hops and 256 visited nodes. Each returned hop opens
  that note. A partial result is not proof that no path exists.
- **Canvas:** Choose **Canvas** on the left rail and open a `.canvas` file.
  The native preview draws a fitted viewport with text, file, link and group
  nodes plus their connections. Select a card for its label; a file card can
  open an indexed Vault document. Select a text card and choose **Edit text**
  to type directly on the card. Use **Save** or Ctrl+Enter to commit,
  or Esc to cancel. **Undo text** restores the last edit on that board;
  **Reload** reads the latest disk version. The board does not fetch link targets.
- **Base:** Choose **Base** on the left rail. Show up to four property
  columns, filter across all fields or a selected column, click headings
  for typed sorting, and open a note from its row. Select an existing
  text, number, boolean, date or list value to type inside its cell. Use
  **Save** or Enter (Ctrl+Enter for text) to save and finish, or Esc to
  cancel the current draft. With the grid focused, Enter starts editing the
  first writable cell on the page. Tab and Shift+Tab save the current cell
  then continue in row order, skipping missing and read-only values. At
  either end, they save and finish without wrapping. An invalid value,
  active IME composition, or disk conflict keeps the draft in the same cell.
  Each save writes to the original Markdown note; this is not a multi-cell
  transaction. The type stays the same;
  block-list length cannot change. **Undo edit** reverts the latest Base
  write when the file still matches what was saved. **Refresh** reindexes
  known notes; externally added files are discovered by the Vault watcher.
- **Dataview:** In **Reading**, a `dataview` fence renders read-only query results
  that navigate to the original notes. **Refresh** rereads the property snapshot
  used by Base. In Live or Source, edit the fence as Markdown.
- **Live editing:** Click the body to write immediately. The active line and
  selection show source; inactive lines can show ATX headings, list markers,
  tasks, simple bold/code/Wiki spans. Click an inactive task's gutter checkbox
  to toggle it. Source exposes all the Markdown without clearing the edit
  buffer or undo history. Reading uses the separate Markdown renderer;
  complex blocks such as embeds and Dataview results are not editable widgets
  inside Live.
- **Properties:** The Live property table edits existing text, numbers, dates,
  booleans and flat lists. Press Enter or Apply in a cell, or click a Boolean
  toggle. Edits use the note's undo and save history. Block lists can keep
  their item count and comments; use Source to change their length, add or
  remove fields, or edit unsupported YAML. Short property lists take less
  vertical space; click **Properties** to collapse them, or **Show YAML**
  to inspect the original header.
- **Tags:** The `tags` property has its own chip list. Enter a tag and press
  Enter or **+ Add**, click a chip to rename it, or use its **×** to remove it.
  Tags support nested names such as `project/next`. Adding and removing tags
  works in both inline and block YAML lists without editing YAML syntax.
- **Markdown tables:** Supported tables are grids in the Live editor itself.
  Click a cell and type; Enter and Shift+Enter move to the next or previous
  cell, and arrow keys also navigate. Ctrl+A selects the current cell.
  Single-line edits use the same save and undo history as the surrounding
  text. Literal pipes are escaped and alignment and untouched source are
  preserved. Long cells are clipped at their edges, with the active cell
  following the caret. Selecting a cell reveals **Add row**, **Drop row**,
  **Add col**, and **Drop col** below the editor. Insertions go below
  or to the right of that cell and focus the new cell. Deletes remove the
  active row or column, except for the header row and the final column.
  Each action is one undo step; surviving cells and alignments keep their
  original source bytes. This covers up to 16 top-level rectangular tables
  with outer pipes, up to 8 columns and 200 rows (including the header) per
  table, and up to 4096 characters per cell including padding. Use Source
  for other layouts, reordering, alignment changes, or multi-cell paste. The pinned
  toolkit still reserves Tab for moving between workspace controls.
- **Saving:** The editor flushes after 600 ms of idle time, on navigation or
  normal window close; **Save** or Ctrl+S flushes confirmed text immediately.
  IME candidates are not saved. A failed save keeps the draft and blocks
  navigation that would discard it. Copy the draft or confirm **Reload disk…**
  to discard it and reopen the external file. Successful writes refresh the
  Reading view, backlinks, and loaded Base/Dataview properties.
- **Focus and compact windows:** **Focus** hides both side panes; the left rail
  can restore navigation directly. At narrow sizes, **Context** opens the
  right pane on demand and replaces the Explorer when there is not room for
  both. Rail commands are icon-only; hover or keyboard focus shows the
  command name in the status bar. The rail also switches between the light
  and dark palettes. Set `ENGINE_REDUCE_MOTION=1` to skip rail press motion.

## Behavior and boundaries

- **Local Vault:** Indexes regular `.md` and `.markdown` notes, `.canvas` boards, and `.base` definitions,
  including nested and Unicode paths. Hidden entries, unsupported files and symlinks are skipped.
  Opening a Vault does not initialize directories or write metadata. The
  screenshot tool refuses to write inside the opened Vault or over an existing
  file. This is a local desktop workspace, not an isolation boundary against a
  process concurrently replacing paths.
- **Save scope:** The editor supports UTF-8 Markdown notes up to
  512 KiB. It compares current bytes with the original and refuses to replace
  a changed file, retaining the draft to copy or discard. Save stages a
  temporary sibling and uses rename; it preserves ordinary permissions and
  refuses symlinks, hard-linked files and files without owner-write permission.
  Failed note saves can checkpoint a private draft for explicit recovery from
  **Drafts**. If that store is unavailable on normal close, the app attempts an
  emergency file under `/tmp` and reports its path. This is not a forced-exit,
  cross-process compare-and-swap, or power-loss guarantee. Base value and Canvas text
  saves and their undo operations use the same guarded replacement.
  Dataview results are read-only. General rename, move, and deletion
  are not implemented.
- **Search:** Typing filters note names and paths. **Search contents** explicitly
  scans bounded note text in addition to paths (up to 512 files or 16 MiB per
  scan) and labels partial results. The list is paged; opening a note reads only
  that file, up to 4 MiB. The directory scan rejects more than 50,000 entries or
  more than 64 levels of nesting. Text scans keep matching paths after the
  content budget is exhausted. The interactive app polls for disk changes;
  it does not subscribe to OS filesystem events or maintain a disk index.
- **Preview and links:** A native renderer uses the pure NPL Markdown AST with
  GFM and Obsidian syntax. Leading frontmatter is skipped, not interpreted as
  properties. Wiki navigation checks Vault-root paths, sibling paths and then
  unique basenames. Ambiguous targets are not guessed; exact heading fragments
  are matched case-insensitively and opened as sections. Unmatched fragments,
  including Obsidian block IDs, are reported without claiming a jump.
  Markdown-link navigation, embedded media and frontmatter aliases are not implemented.
- **Linked mentions:** Opening a Vault scans up to 128 notes and 256 KiB for
  backlinks. Incomplete results are marked in Context; outgoing links come from
  the full parsed current note. Very long lists and note bodies are bounded in
  the UI. The relationship index is refreshed when the Vault scan changes;
  reopening forces a rescan.
- **Canvas compatibility:** Preview input is capped at 1 MiB, 512 nodes and
  1,024 edges. Invalid geometry, duplicate IDs and missing edge endpoints
  produce an error. A text edit changes only the target JSON value and supports
  up to 64 Ki characters per edited card. Custom colors, rendered Markdown
  inside cards, attachments, zoom/pan, and editing geometry or edges are not supported.
- **Base coverage:** Indexes on demand, with limits of 1,024 attempts,
  8 MiB total, and 256 KiB per note. The supported frontmatter subset
  includes text, numbers, booleans, null, dates written as `YYYY-MM-DD`,
  and flat lists, with a 64 Ki-character header cap. Unsupported and
  duplicate fields are omitted and partial coverage is shown. Base here
  does not write Obsidian `.base` definitions or run Dataview scripts.

### Saved Base definitions

If a Vault contains a visible `.base` file, select **Base → Saved Bases**.
Choose a file, switch its named table views and select a row to open the
original Markdown note. **Reload** re-reads both the definition and the
property snapshot; **Vault properties** returns to the editable sheet.

This is a read-only subset of the [Bases format](https://help.obsidian.md/bases/syntax):

```yaml
views:
  - type: table
    name: Projects
    order:
      - file.name
      - note.status
      - note.priority
    limit: 50
```

Only a top-level `views` block, named table views, block column lists and optional
limits are accepted. It uses indexed Markdown notes and includes a path link
in each row even when `file.name` is omitted. Filters, formulas, other view
types, and unknown configuration keys report an inline diagnostic instead of
silently rendering different data. Opening or reloading never changes the
definition or its notes. Configuration writes, embedding and multi-cell
transactions remain unimplemented.

## Dataview syntax

Put each clause on its own line. For example:

````markdown
```dataview
TABLE priority, status, due
FROM "Projects"
WHERE status = "review"
WHERE priority > 0
SORT priority ASC
LIMIT 20
```
````

- Start with `LIST` (note paths only) or `TABLE` followed by one to four comma-separated property names.
  Use unquoted names starting with an ASCII letter or underscore, followed by letters, digits, underscores, dots or hyphens.
- Optional clauses must appear in this order: `FROM` with quoted Vault-relative folders
  and YAML `#tag` sources,
  up to eight `WHERE property = | < | > literal` lines (combined with AND),
  `SORT property [ASC|DESC]`, then `LIMIT 1..100`. Folder sources include
  descendants. Tag sources use the indexed YAML `tags` property, ignore case,
  and match nested tags by segment (`#field` matches `field/spring`, not `fields`).
  Join up to 16 sources with `AND` or `OR`. For example,
  `FROM "Projects" AND #field OR #inbox` matches tagged project notes plus
  all notes tagged inbox. AND binds tighter than OR. Parentheses, negation,
  and tags written only in the note body are not supported.
- Literals are double-quoted JSON strings, decimal numbers, booleans, null,
  or bare dates such as `2027-01-08`. Text uses Base's case-insensitive
  comparison. Types are not coerced; null equality does not match absent
  properties. Default sorting is by `file.path ASC`; a property sort keeps
  missing and null values last, with the path as a stable tiebreaker.
- The default and maximum result limit is 100; the card reports matches
  before LIMIT and displays up to five results per page. Only the first
  12 Dataview blocks per note are evaluated, with up to 4,096 characters
  per query. Counts reflect the indexed snapshot, not unread notes.
- This is a DQL subset, not full Obsidian Dataview compatibility. Functions,
  inline queries, expressions, body tags, source combinations, and DataviewJS execution
  are not supported. An unsupported clause shows a diagnostic rather than
  silently running a different query.

See the [development handbook](DEVELOPMENT.md) for subpackage boundaries and
the Base, Dataview and editing sequence. No plugin runtime or native installer
is included here.
