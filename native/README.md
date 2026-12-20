# Crafactory Engine native Vault reader

This is the first NPL/mynpl migration slice, alongside the Electron application.
It opens an existing Vault as a read-only directory. The regular Engine startup,
storage format, release workflows, and plugin host are unchanged.

## Linux development

Install the current NPL SDK with `npl` on PATH (use `NPL_TOOLCHAIN` if
the SDK prefix is not the parent of its `bin` directory). Install Git, CMake,
Ninja, X11/FreeType/Fontconfig development libraries, unzip, and a Vulkan driver.
On Ubuntu, the [native workflow](../.github/workflows/native-vault.yml) lists the
packages used for verification.

From the Engine repository root:

```bash
bash native/verify-linux.sh
```

The script fetches the exact merged mynpl revision in `native/mynpl.rev`, builds
the UI library, runs locked NPL tests, builds `engine-native` and captures
both light and dark frames with the tracked fixture Vault. It prints a unique
`native/build/verify.*` directory containing the binary and the frames. To start
the desktop app, run the printed binary with an optional Vault directory:

```bash
NPL_NATIVE_PATH="$PWD/native/.deps/mynpl/lib/npl/native" \
  native/build/verify.REPLACE_ME/engine-native native/tests/fixtures/vault
```

If needed, add the SDK's `lib/npl` directory to `LD_LIBRARY_PATH`. With no
argument, paste a local directory in the Vault field and click **Open Vault**.
Click it again to refresh the file list. There is no folder chooser yet.

## Behavior and boundaries

- **Read only:** Indexes regular `.md` and `.markdown` notes, including nested
  and Unicode paths. Hidden entries, non-Markdown files and links are skipped.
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
- **Preview and links:** Reuses Fieldbook's document preview and the pure-NPL
  Markdown package with GFM and Obsidian syntax. Leading frontmatter is skipped
  in rendered Markdown; it is not interpreted as properties. Wiki navigation
  looks up existing notes by Vault-relative path, sibling path, or unique
  basename. Unknown/ambiguous targets stay unresolved. Heading/block fragments
  are preserved in navigation status but are not scrolled into position.
  Markdown-link navigation, embeds and frontmatter aliases are not implemented.

The next slice is editing and atomic save with conflict detection, followed by
file-byte and Electron round-trip checks. No plugin runtime, write path, or
native installer is included here.
