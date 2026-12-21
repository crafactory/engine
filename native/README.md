# Crafactory Engine native knowledge workspace

This is the first NPL/mynpl migration slice, alongside the Electron application.
It opens an existing Vault as a read-only directory. The regular Engine startup,
storage format, release workflows, and plugin host are unchanged.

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
the UI library through the NPL package driver, runs locked tests for eight subpackages and the workspace,
builds `engine-native` and captures wide light, wide dark, compact light,
local map, quick-open, and light/dark frames for both Canvas and Base with the
tracked Northstar fixture Vault. It prints a unique
`native/build/verify.*` directory containing the binary and the frames. To start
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
- **Canvas:** Choose **CV** on the left rail and open a `.canvas` file.
  The native preview draws a fitted viewport with text, file, link and group
  nodes plus their connections. Select a card for its label; a file card can
  open an indexed Vault document. The preview does not fetch link targets.
- **Base:** Choose **DB** on the left rail. This is a read-only table over
  Vault notes and their frontmatter properties. Show up to four property
  columns, filter across all fields or a selected column, click headings
  for typed sorting, and open a note from its row. **Refresh** rereads
  properties for the current Vault file snapshot; reopen the Vault to
  discover files added since it was opened.
- **Focus and compact windows:** **Focus** hides both side panes; the left rail
  can restore navigation directly. At narrow sizes, **Context** opens the
  right pane on demand and replaces the Explorer when there is not room for
  both. The rail also switches between the light and dark palettes.

## Behavior and boundaries

- **Read only:** Indexes regular `.md` and `.markdown` notes and `.canvas` boards,
  including nested and Unicode paths. Hidden entries, unsupported files and symlinks are skipped.
  Opening a Vault does not initialize directories or write metadata. The
  screenshot tool refuses to write inside the opened Vault or over an existing
  file. This is a local desktop reader, not an isolation boundary against a
  process concurrently replacing paths.
- **Search:** Typing filters note names and paths. **Search contents** explicitly
  scans bounded note text in addition to paths (up to 512 files or 16 MiB per
  scan) and labels partial results. The list is paged; opening a note reads only
  that file, up to 4 MiB. The directory scan rejects more than 50,000 entries or
  more than 64 levels of nesting. Search and indexing are synchronous in this
  first Linux preview; there is no background index or filesystem watch.
  Text scans keep matching paths even after the content budget is exhausted.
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
  the UI. Reopen the Vault to refresh the index.
- **Canvas compatibility:** Preview input is capped at 1 MiB, 512 nodes and
  1,024 edges. Invalid geometry, duplicate IDs and missing edge endpoints
  produce an error. Custom colors, rendered Markdown inside cards, attachments,
  zoom/pan, editing and saving are not part of this preview.
- **Base coverage:** Indexes on demand, with limits of 1,024 attempts,
  8 MiB total, and 256 KiB per note. The supported frontmatter subset
  includes text, numbers, booleans, null, dates written as `YYYY-MM-DD`,
  and flat lists, with a 64 Ki-character header cap. Unsupported and
  duplicate fields are omitted and partial coverage is shown. Base here
  does not open or save Obsidian `.base` definitions or run Dataview scripts.

See the [development handbook](DEVELOPMENT.md) for subpackage boundaries and
the Base, Dataview and editing sequence. No plugin runtime, write path or
native installer is included here.
