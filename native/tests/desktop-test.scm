(import (scheme base) (scheme file) (npl test)
        (npl ui) (npl ui automation)
        (only (npl ui scene) node-parent node-prop-ref)
        (fieldbook showcase) (engine vault) (engine desktop))

(define fixtures (if (file-exists? "native/tests/fixtures/vault/00 Home.md")
                     "native/tests/fixtures/vault" "tests/fixtures/vault"))

(define (find-id ui id)
  (ui-auto-find ui (lambda (node) (equal? id (node-prop-ref node 'engine-id #f)))))

(define (click ui id)
  (let ((node (find-id ui id)))
    (unless node (error "Missing Engine control" id))
    (ui-auto-click! ui node)))

(define (click-wiki ui label)
  (let ascend ((node (ui-auto-find-text ui (string-append "↗ " label))))
    (unless node (error "Missing Wiki action" label))
    (if (eq? 'wiki (node-prop-ref node 'studio-id #f)) (ui-auto-click! ui node)
        (ascend (node-parent node)))))

(test-begin "Engine native desktop")

(test-group "An empty launch can open a real Vault"
  (set-theme! (studio-palette "Graphite" #f))
  (let ((ui (ui-auto-mount ((engine-view #f #f)) 1120 720)))
    (test-assert "starts without sample notes" (not (find-id ui "00 Home.md")))
    (click ui 'folder)
    (ui-auto-type! ui fixtures)
    (click ui 'open)
    (test-assert "opening a Vault reads the on-disk note" (ui-auto-find-text ui "Team knowledge base"))
    (test-assert "frontmatter is not rendered as body text" (not (ui-auto-find-text-contains ui "tags:")))
    (test-assert "Obsidian callout renders" (ui-auto-find-text ui "Read-only preview"))
    (test-assert "GFM table renders" (ui-auto-find-text ui "Vault navigation"))
    (click-wiki ui "Unresolved example")
    (test-assert "unresolved targets do not replace the current note"
                 (ui-auto-find-text ui "Team knowledge base"))
    (test-assert "unresolved target is explicit"
                 (ui-auto-find-text ui "Unresolved Wiki link: Unwritten note"))
    (click-wiki ui "Read the storage decision")
    (test-assert "Wiki action navigates to another on-disk note"
                 (ui-auto-find-text ui "Storage decision"))
    (test-assert "fragment remains visible without claiming a jump"
                 (ui-auto-find-text-contains ui "#Decision"))
    (click-wiki ui "Retention policy")
    (test-assert "sibling Wiki target works" (ui-auto-find-text ui "Retention policy"))))

(test-group "Search, select and prove content came from the Vault"
  (set-theme! (studio-palette "Graphite" #f))
  (let ((ui (ui-auto-mount ((engine-view (vault-open fixtures) #f)) 1120 720)))
    (click ui 'search)
    (ui-auto-type! ui "storage")
    (test-assert "live path search hides other notes" (not (find-id ui "00 Home.md")))
    (click ui "Projects/Storage.md")
    (test-assert "selected note body is on screen"
                 (ui-auto-find-text-contains ui "Lantern provenance")))
  (let ((ui (ui-auto-mount ((engine-view (vault-open fixtures) #f)) 1120 720)))
    (click ui 'search)
    (ui-auto-type! ui "lantern provenance")
    (test-assert "title filter does not claim to search content" (not (find-id ui "Projects/Storage.md")))
    (click ui 'search-text)
    (test-assert "explicit content search adds the match" (find-id ui "Projects/Storage.md"))
    (click ui "Projects/Storage.md")
    (test-assert "result opens the matched note" (ui-auto-find-text ui "Storage decision"))
    (click ui 'theme)
    (test-assert "theme toggles without resetting the note" (ui-auto-find-text ui "Storage decision"))))

(test-end "Engine native desktop")
(finish-tests "Engine native desktop")
