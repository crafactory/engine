(import (scheme base) (scheme file) (scheme process-context) (npl test)
        (only (npl fs) fs-realpath fs-make-directory fs-symlink fs-delete-file fs-rename
              make-directory* delete-directory* path-join)
        (only (npl string) string-contains)
        (engine vault) (engine base-index) (crafactory graph) (crafactory canvas)
        (crafactory base-query) (crafactory properties))

(define fixtures (if (file-exists? "native/tests/fixtures/vault/00 Home.md")
                     "native/tests/fixtures/vault" "tests/fixtures/vault"))

(define (fails? thunk)
  (guard (_ (else #t)) (thunk) #f))

(test-begin "Native Vault")

(test-group "Read real Engine-format notes"
  (let ((book (vault-open fixtures)))
    (test-equal "canonical root" (fs-realpath fixtures) (vault-root book))
    (test-equal "only visible Markdown files in stable path order"
                '("00 Home.md" "Projects/Policy.markdown" "Projects/Storage.md" "Reference/项目.md"
                  "Research/Cold Storage.md" "Research/Interviews/Field sessions.md"
                  "Research/Storage evidence/Findings.md" "Research/Working principles.md")
                (vault-notes book))
    (test-equal "search path case-insensitively" '("Projects/Storage.md")
                (vault-search-paths book " projects/STORAGE "))
    (test-equal "search Unicode filenames" '("Reference/项目.md") (vault-search-paths book "项目"))
    (let-values (((paths incomplete?) (vault-search-text book "LANTERN PROVENANCE")))
      (test-equal "content search is not just a filename match" '("Projects/Storage.md") paths)
      (test-assert "small fixture search completes" (not incomplete?)))
    (test-assert "disk contents include frontmatter before preview processing"
                 (string-contains (utf8->string (vault-read book "00 Home.md")) "tags:"))
    (for-each
      (lambda (path) (test-assert "unindexed paths cannot be read"
                       (fails? (lambda () (vault-read book path)))))
      '("../escape.md" ".obsidian/ignored.md" "not-a-note.txt" "projects/storage.md"))))

(test-group "Wiki links and note bodies"
  (let ((book (vault-open fixtures)) (source "Projects/Storage.md"))
    (test-equal "workspace-root note plus fragment" '("Projects/Storage.md" . "Decision")
                (vault-resolve-wiki book "00 Home.md" "projects/storage#Decision"))
    (test-equal "sibling Markdown extension" '("Projects/Policy.markdown" . #f)
                (vault-resolve-wiki book source "./Policy"))
    (test-equal "local fragment retains source" (cons source "^block-id")
                (vault-resolve-wiki book source "#^block-id"))
    (test-equal "unique Unicode basename" '("Reference/项目.md" . #f)
                (vault-resolve-wiki book source "项目"))
    (test-equal "explicit basename keeps its extension" '("Reference/项目.md" . #f)
                (vault-resolve-wiki book source "项目.md"))
    (test-assert "explicit basename does not select a different extension"
                 (not (vault-resolve-wiki book source "项目.markdown")))
    (for-each
      (lambda (path) (test-assert "unsafe or unknown Wiki target is inert"
                        (not (vault-resolve-wiki book source path))))
      '("https://elsewhere.test/Storage" "/Storage" "..\\Storage" "../Storage"
        ".obsidian/ignored" "Reference/../Storage" "unknown" "Projects/")))
  (test-equal "closed BOM and CRLF frontmatter"
              "# Title\r\n" (note-markdown-body (string-append (string (integer->char #xfeff))
                                                   "---\r\ntags: []\r\n---\r\n# Title\r\n")))
  (test-equal "unclosed frontmatter keeps content" "---\n# Title" (note-markdown-body "---\n# Title")))

(test-group "Bounded relation index and Wiki ambiguity"
  (let* ((book (vault-open fixtures)) (index (vault-link-index book)))
    (test-assert "small fixture index is complete" (not (graph-partial? index)))
    (test-equal "nested Markdown links and duplicates produce unique incoming notes"
                '("00 Home.md" "Research/Interviews/Field sessions.md")
                (vault-backlinks index "Projects/Storage.md"))
    (let-values (((chain partial?) (graph-shortest-path index "Research/Working principles.md"
                                                        "Projects/Policy.markdown" 8 256)))
      (test-equal "real multi-hop links resolve across folders and Markdown extensions"
                  '("Research/Working principles.md" "00 Home.md" "Projects/Policy.markdown") chain)
      (test-assert "real path has complete coverage" (not partial?))))
  (let* ((root (or (get-environment-variable "ENGINE_NATIVE_TEST_TMP")
                   (if (file-exists? "native/package.meta") "native/build" "build")))
         (work (path-join root "vault-large-index-test")))
    (define (write-note path text)
      (call-with-output-file (path-join work path) (lambda (p) (write-string text p))))
    (dynamic-wind
      (lambda () (make-directory* root) (fs-make-directory work))
      (lambda ()
        (do ((i 0 (+ i 1))) ((= i 512))
          (write-note (string-append "A" (number->string i) ".md") ""))
        (write-note "Proposal: North.md" "# Proposal")
        (write-note "Twin.md" "")
        (write-note "Twin.markdown" "")
        (let ((book (vault-open work)))
          (test-equal "colon in a Linux filename and Wiki link" '("Proposal: North.md" . #f)
                      (vault-resolve-wiki book "A0.md" "Proposal: North"))
          (test-assert "extensionless ambiguous targets stay unresolved"
                       (not (vault-resolve-wiki book "A0.md" "Twin")))
          (test-equal "explicit extension disambiguates" '("Twin.md" . #f)
                      (vault-resolve-wiki book "A0.md" "Twin.md"))
          (test-assert "relationship file cap is reported" (graph-partial? (vault-link-index book)))
          (let-values (((paths incomplete?) (vault-search-text book "Proposal: North")))
            (test-equal "path match survives exhausted content scan" '("Proposal: North.md") paths)
            (test-assert "truncated content scan is reported" incomplete?))))
      (lambda () (delete-directory* work)))))

(test-group "No implicit writes, no symlink traversal"
  (let* ((root (or (get-environment-variable "ENGINE_NATIVE_TEST_TMP")
                   (if (file-exists? "native/package.meta") "native/build" "build")))
         (work (path-join root "vault-test"))
         (inside (path-join work "inside"))
         (outside (path-join work "secret.md"))
         (note (path-join inside "Note.md")))
    (dynamic-wind
      (lambda () (make-directory* root) (fs-make-directory work))
      (lambda ()
        (fs-make-directory inside)
        (call-with-output-file outside (lambda (p) (write-string "outside the Vault" p)))
        (call-with-output-file note (lambda (p) (write-string "# Inside" p)))
        (call-with-output-file (path-join inside "Other.md") (lambda (_) #f))
        (fs-make-directory (path-join inside "Sibling"))
        (call-with-output-file (path-join inside "Sibling" "Other.md") (lambda (_) #f))
        (fs-make-directory (path-join inside "Folder"))
        (call-with-output-file (path-join inside "Folder" "Duplicate.md") (lambda (_) #f))
        (call-with-output-file (path-join inside "Sibling" "Duplicate.md") (lambda (_) #f))
        (fs-symlink (fs-realpath outside) (path-join inside "Escaped.md"))
        (fs-symlink (fs-realpath work) (path-join inside "Escaped folder"))
        (let ((book (vault-open inside)))
          (test-equal "outside file and directory symlinks are not indexed"
                      '("Folder/Duplicate.md" "Note.md" "Other.md" "Sibling/Duplicate.md" "Sibling/Other.md")
                      (vault-notes book))
          (test-assert "ambiguous basename does not pick an arbitrary note"
                       (not (vault-resolve-wiki book "Note.md" "Duplicate")))
          (test-equal "root path wins over sibling" '("Other.md" . #f)
                      (vault-resolve-wiki book "Sibling/Duplicate.md" "Other"))
          (test-assert "opening a directory does not create metadata"
                       (not (file-exists? (path-join inside ".crafactory"))))
          (test-equal "note reads preserve bytes" "# Inside" (utf8->string (vault-read book "Note.md")))
          (fs-delete-file note)
          (fs-symlink (fs-realpath outside) note)
          (test-assert "a formerly indexed path replaced with a symlink is rejected"
                       (fails? (lambda () (vault-read book "Note.md"))))
          (let ((folder (path-join inside "Folder")) (moved (path-join work "OldFolder")))
            (fs-rename folder moved)
            (fs-symlink (fs-realpath moved) folder)
            (test-assert "a formerly indexed directory replaced with a symlink is rejected"
                         (fails? (lambda () (vault-read book "Folder/Duplicate.md"))))))
        (let ((large (path-join inside "Large.md")))
          (call-with-port (open-binary-output-file large)
            (lambda (p)
              (let ((chunk (make-bytevector 16384 65)))
                (do ((i 0 (+ i (bytevector-length chunk)))) ((>= i note-byte-limit))
                  (write-bytevector chunk p))
                (write-u8 65 p))))
          (let ((book (vault-open inside)))
            (test-assert "oversized note is rejected before rendering"
                         (fails? (lambda () (vault-read book "Large.md"))))
            (let-values (((paths incomplete?) (vault-search-text book "Large")))
              (test-equal "an oversized note remains discoverable by name" '("Large.md") paths)
              (test-assert "content search reports omitted oversized notes" incomplete?)))))
      (lambda () (delete-directory* work)))))

(test-group "Canvas files use the same read-only storage boundary"
  (let* ((book (vault-open fixtures)) (path "Boards/Research map.canvas")
         (board (canvas-parse (vault-read-canvas book path))))
    (test-equal "native Vault indexes boards separately" (list path) (vault-canvases book))
    (test-equal "real canvas node count" 6 (length (canvas-nodes board)))
    (test-equal "real canvas edge count" 5 (length (canvas-edges board)))
    (test-assert "canvas is not an allowed Markdown read" (fails? (lambda () (vault-read book path))))
    (test-assert "canvas cannot read arbitrary files"
      (fails? (lambda () (vault-read-canvas book "../Research map.canvas"))))))

(test-group "Read-only property index"
  (let* ((book (vault-open fixtures)) (index (vault-base-index book)) (rows (base-index-rows index)))
    (test-equal "notes without frontmatter still appear" 8 (length rows))
    (test-assert "small fixture properties are fully covered" (not (base-index-partial? index)))
    (test-equal "metadata is indexed from the same real files the reader opens"
      '("Projects/Storage.md" "Projects/Policy.markdown")
      (map base-row-path (base-query rows '(#("tags" contains "storage")) "priority" #t)))
    (test-eq "dates keep their type through storage and query" 'date
      (property-kind (base-cell (car rows) "due"))))
  (let* ((root (or (get-environment-variable "ENGINE_NATIVE_TEST_TMP")
                   (if (file-exists? "native/package.meta") "native/build" "build")))
         (work (path-join root "vault-properties-test")))
    (define (put name text)
      (call-with-output-file (path-join work name) (lambda (p) (write-string text p))))
    (dynamic-wind
      (lambda () (make-directory* root) (fs-make-directory work))
      (lambda ()
        (put "Small.md" "---\nstatus: active\nlayout: {a: b}\n---\n# Small")
        (put "Oversize.md" (make-string (+ 1 (* 256 1024)) #\x))
        (let* ((index (vault-base-index (vault-open work))) (rows (base-index-rows index)))
          (test-equal "total counts even the unread rows" 2 (base-index-total index))
          (test-equal "oversize note is not a blank row" '("Small.md") (map base-row-path rows))
          (test-assert "unsupported metadata and read limits leave coverage gaps" (base-index-partial? index))
          (test-equal "unsupported field counts by note" 1 (base-index-unsupported index))
          (test-equal "recognized properties survive an unsupported field" "active"
            (property-value (base-cell (car rows) "status")))))
      (lambda () (delete-directory* work)))))

(test-end "Native Vault")
(finish-tests "Native Vault")
