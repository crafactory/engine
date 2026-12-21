# Trusted-renderer real-plugin tests

Unchanged upstream release bytes, pinned in `compatibility/community-corpus.json`, are loaded only into disposable Linux x64 vaults. Explicit trusted renderer is **not sandboxed**. These outcomes do not supersede default Worker failures or establish full plugin compatibility. No installed reference application or Windows/macOS/mobile differential test has been performed.

## Git workflow expansion

[PR #84](https://github.com/crafactory/engine/pull/84) expands the unchanged Git
2.42.0 workflow in `e2e-desktop/git-acceptance.ts`. It exercises the documented
[Source Control and History features](https://publish.obsidian.md/git-doc/Features)
with UI input and real repository/index bytes: working/staged diff, Unicode editing
and saved/native refresh, individual stage/unstage, staged-only commit preserving
an unstaged sentinel, local bare push/peer pull, and a child-commit history diff
that excludes newer working edits. Closing every plugin pane preserves the note.

The root commit has no parent; the pinned plugin's history diff errors when it
asks Git for that nonexistent parent. This remains an observed limitation, not
a repaired or accepted full-history claim. Credentials, Internet remotes, signing,
hooks, automatic backup, conflicts, other diff modes and Android Git were not tested.
Five original owned Electron contracts separately cover DOM attributes, shared
roots, checked real-disk existence/read, header reuse and controlled text writes;
they are host regression evidence, not additional upstream plugin certification.

## Earlier pinned package evidence

| Plugin | Tag / manifest | Observed outcome | First blocker or bounded workflows | Upstream |
|---|---|---|---|---|
| Dataview | 0.5.70 / 0.5.68 | BOUNDED_WORKFLOWS_PASS | Bounded workflows: TABLE file.name/file.mtime; TASK; LIST FROM folder; LIST WHERE file.name; LIST SORT/LIMIT; GROUP BY folder; FLATTEN etags; DataviewJS; dv.view custom view; inline query | [Dataview](https://github.com/blacksmithgu/obsidian-dataview) |
| Templater | 2.26.0 / 2.26.0 | BOUNDED_WORKFLOWS_PASS | Bounded workflows: template folder, toggle and dropdown settings persist across restart; dangerous setting cancel/confirm persists locally across restart; startup template runs and creates an exact note after restart; user script function inserts exact output; template hotkey list add/delete and restart persistence; insert template into active note; persist exact editor content; disable/re-enable re-registers command; create new note from template and open exact content | [Templater](https://github.com/SilentVoid13/Templater) |
| Calendar (Beta) | 2.0.0-beta.2 / 2.0.0 | BOUNDED_WORKFLOWS_PASS | Bounded workflows: open calendar view; create today daily note from template; exact daily note content and open | [Calendar (Beta)](https://github.com/liamcain/obsidian-calendar-plugin) |
| Advanced Tables | 0.23.2 / 0.23.2 | BOUNDED_WORKFLOWS_PASS | Bounded workflows: format table at cursor; exact editor/disk persistence | [Advanced Tables](https://github.com/tgrosinger/advanced-tables-obsidian) |
| Reading Time | 1.1.2 / 1.1.2 | BOUNDED_WORKFLOWS_PASS | Bounded workflows: 400-word document at 200 wpm; reading speed setting saves 100 wpm; reading/source transition retains 4 min; editor-change: 800 words -> 8 min; 10-word selection modal at 100 wpm; Escape closes modal; disable removes status and settings; re-enable restores setting and 8 min | [Reading Time](https://github.com/avr/obsidian-reading-time) |
| Excalidraw | 2.29.1 / 2.29.1 | BOUNDED_WORKFLOWS_WITH_ERRORS | Unsupported Obsidian capability: Obsidian core Canvas plugin. See docs/PLUGIN-COMPATIBILITY.md. Bounded workflows: create drawing Markdown; draw rectangle via real canvas pointer input; save changes to actual vault file; switch documents without destroying the view; restart application, reopen saved drawing and verify exact rectangle identity and dimensions | [Excalidraw](https://github.com/zsviczian/obsidian-excalidraw-plugin) |
| Tasks | 8.6.0 / 8.6.0 | BOUNDED_WORKFLOWS_PASS | Bounded workflows: not-done query renders a task from another note and excludes completed tasks; checking a rendered task persists completion to the original note and refreshes the query | [Tasks](https://github.com/obsidian-tasks-group/obsidian-tasks) |
| Git | 2.42.0 / 2.42.0 | BOUNDED_WORKFLOWS_PASS | Bounded workflows: explicit native profile uses real Node modules; stage current file updates the real index; commit staged with specific message creates a local commit containing the edit; push updates a disposable local bare remote; pull imports a peer commit and refreshes the real editor; no credentials or Internet remote used | [Git](https://github.com/vinzent03/obsidian-git) |
| Copilot | 4.0.17 / 4.0.17 | STARTUP_WITH_ERRORS | Copilot failed to start. CompatibilityError: Unsupported Obsidian capability: App.secretStorage. See docs/PLUGIN-COMPATIBILITY.md.     at ee (engine://app/assets/App-7tCq-zoE.js:668:3434)     at Object.get (engine://app/assets/App-7tCq-zoE.js:668:3605)     at UA.isAvailable (blob:engine://app/a2e037da-2d1d-41ee-8add-92b8fdc42f78:1189:4232)     at m5r (blob:engine://app/a2e037da-2d1d-41ee-8add-92b8fdc42f78:2428:18714)     at f8t (blob:engine://app/a2e037da-2d1d-41ee-8add-92b8fdc42f78:2428:19014)     at qRe.loadSettings (blob:engine://app/a2e037da-2d1d-41ee-8add-92b8fdc42f78:4279:17601)     at async qRe.initialize (blob:engine://app/a2e037da-2d1d-41ee-8add-92b8fdc42f78:4279:1834) | [Copilot](https://github.com/logancyang/obsidian-copilot) |
| Style Settings | 1.0.9 / 1.0.9 | BOUNDED_WORKFLOWS_PASS | Bounded workflows: parse original @settings CSS using the documented rescan event; expand real class-toggle, variable-text, variable-select, variable-number and variable-number-slider settings; UI changes affect computed CSS and persist exact plugin data; range Home/ArrowRight events update slider and formatted CSS; search filters controls and clear restores them; application restart and re-enable restore all five controls, computed CSS and persisted values; theme/snippet management and other setting kinds unverified | [Style Settings](https://github.com/obsidian-community/obsidian-style-settings) |
| Kanban | 2.0.51 / 2.0.51 | BOUNDED_WORKFLOWS_PASS | None in the tested board/list/card/edit/completion/pointer-move workflow; other movement and integration modes unverified Bounded workflows: create board and list using real embedded Markdown input; submit a card and verify unchecked Markdown persistence; double-click edit a card through the owned embedded editor; open board settings and enable visible completion checkbox; complete card and create a second list; real frame-paced pointer drag moves completed card between lists; verify section ownership, checked Markdown, saved checkbox configuration and exact bytes across document switch; restart application, re-enable and verify moved card, checked state and exact saved Markdown; other drag/order modes and cross-plugin integrations unverified | [Kanban](https://github.com/obsidian-community/obsidian-kanban) |

`STARTUP_ONLY` means startup completed and the enabled switch became checked. It does not certify any plugin commands, custom view, rendering or later background behavior. `LOAD_ERROR` does not diagnose which unavailable class caused the generic error. Only the workflows explicitly listed above received positive functional assertions, through real UI inputs and JSON persistence. Reading Time format variants, invalid inputs, exact timing, frontmatter/CJK/word-count edge cases, multiple leaves and all reference behavior remain unverified. Dataview query/expression/view coverage remains bounded.

## Reproduction

```sh
ENGINE_PLUGIN_CORPUS=/tmp/engine-plugin-corpus node scripts/corpus.mjs
ENGINE_PLUGIN_CORPUS=/tmp/engine-plugin-corpus \
ENGINE_RENDERER_CORPUS_REPORT=/tmp/engine-renderer-corpus-results \
xvfb-run -a npm run test:desktop -- e2e-desktop/renderer-corpus.spec.ts
ENGINE_RENDERER_CORPUS_REPORT=/tmp/engine-renderer-corpus-results node scripts/renderer-corpus-report.mjs
```

The former manual `plugin-corpus.yml` workflow ran both modes and is archived
with the frozen Electron build. Optional corpus tests are skipped without the
input directory; skipped is not passed. `E2E_EXECUTABLE_PATH` selects a packaged
app. Third-party bundles/manifests/CSS are never committed, redistributed or
incorporated into Engine; optional upstream stylesheets are hash-verified and
owned by the enabled renderer plugin. Exact hashes, platform, mode, time and
observed workflows are in `compatibility/renderer-community-results.json`.
Plugin repository-license metadata is not a transitive-license audit.

Excalidraw, Kanban, Git and Copilot runs use the explicit native profile with profile-wide filesystem, process, credential and network access. Dataview, Templater, Kanban and Excalidraw use the separate evaluation opt-in. Each JSON row records both grants and the optional stylesheet hash. None of these grants is a per-plugin sandbox.

`STARTUP_WITH_ERRORS` means the switch became enabled but runtime or console errors were observed during the bounded startup observation window. It is not a working-plugin claim. Full runtime/console diagnostics are retained in the JSON evidence, including recoverable warnings in otherwise passing bounded workflows. Startup-only observation includes opening the command palette and waiting 2.5 seconds after searching for the plugin name; it is not continuous background monitoring or command execution acceptance.
