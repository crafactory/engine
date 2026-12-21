(import (scheme base) (scheme file) (npl test) (engine vault) (engine navigation))

(define fixtures (if (file-exists? "native/tests/fixtures/vault/00 Home.md")
                     "native/tests/fixtures/vault" "tests/fixtures/vault"))

(test-begin "Native exploration")

(test-group "Bounded ranking from actual Vault paths"
  (let ((vault (vault-open fixtures)))
    (test-equal "empty query keeps recent order, deduplicates and fills from Vault"
                '("Projects/Storage.md" "Research/Working principles.md" "00 Home.md")
                (quick-note-paths vault "  " '("Projects/Storage.md" "Projects/Storage.md"
                                                "Research/Working principles.md") 3))
    (test-equal "exact title wins over path-only match"
                '("Projects/Storage.md" "Research/Cold Storage.md" "Research/Storage evidence/Findings.md")
                (quick-note-paths vault "STORAGE" '() 3))
    (test-equal "title prefix wins before infix matches"
                '("Projects/Storage.md" "Research/Cold Storage.md")
                (quick-note-paths vault "stor" '() 2))
    (test-equal "queries match Unicode filenames" '("Reference/项目.md")
                (quick-note-paths vault "项目" '() 6))
    (test-equal "an unknown query returns no candidates" '()
                (quick-note-paths vault "Lantern provenance" '() 6))))

(test-group "One-hop graph has no synthetic, duplicate or self nodes"
  (let* ((v (vault-open fixtures)) (current "00 Home.md")
         (graph (local-neighborhood current
                  (vault-backlinks (vault-link-index v) current)
                  '("Projects/Storage#Decision" "Projects/Storage" "Research/Interviews/Field sessions"
                    "Unwritten note" "#Current threads")
                  (lambda (raw) (vault-resolve-wiki v current raw)))))
    (test-equal "mutual notes and same-target fragments coalesce"
                '(("Research/Interviews/Field sessions.md" . mutual)
                  ("Research/Working principles.md" . incoming)
                  ("Projects/Storage.md" . outgoing))
                (car graph))
    (test-assert "small outgoing scan is complete" (not (cdr graph))))
  (let ((index (local-neighborhood "A.md" '("A.md") (make-list 129 "B")
                 (lambda (_) (cons "B.md" #f)))))
    (test-equal "duplicate targets and incoming self-edge still produce one node"
                '(("B.md" . outgoing)) (car index))
    (test-assert "outgoing scan reports truncation" (cdr index))))

(test-end "Native exploration")
(finish-tests "Native exploration")
