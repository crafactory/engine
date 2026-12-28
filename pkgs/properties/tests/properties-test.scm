(import (scheme base) (npl test) (crafactory properties))
(define (lookup fields key) (cdr (assoc key fields)))
(define (edit text name input)
  (let ((plan (property-edit-plan text name input)))
    (if (vector? plan)
        (string-append (substring text 0 (vector-ref plan 0)) (vector-ref plan 2)
                       (substring text (vector-ref plan 1) (string-length text)))
        plan)))
(test-begin "Vault properties")
(let* ((body "** body stays unchanged **\r\n")
       (fixture (string-append (string (integer->char #xfeff)) "---\r\npriority: -2.5 # score\r\n"
                  "status: 'In ''review'''\r\ndue: 2028-02-29\r\nwrong-date: 2100-02-29\r\narchived: false\r\n"
                  "tags: [design, \"road,map\", 'a]b', '引用'] # why ]\r\n"
                  "owners:\r\n  - Kim\r\n  - \"Lin #1\"\r\nempty: []\r\n"
                  "none: # deliberately blank\r\nurl: https://example.net/#agenda\r\n"
                  "summary: Today's notes # preview\r\n...\r\n" body)))
  (let-values (((header actual) (split-frontmatter fixture)))
    (test-assert "BOM and CRLF header recognized" (string? header))
    (test-equal "existing Markdown bytes are not normalized" body actual))
  (let-values (((fields partial?) (properties-read fixture)))
    (test-assert "supported envelope is complete" (not partial?))
    (test-eq "number stays typed" 'number (property-kind (lookup fields "priority")))
    (test-equal "decimal value" -2.5 (property-value (lookup fields "priority")))
    (test-equal "quoted apostrophe" "In 'review'" (property-value (lookup fields "status")))
    (test-eq "valid leap day" 'date (property-kind (lookup fields "due")))
    (test-eq "invalid leap day stays text" 'text (property-kind (lookup fields "wrong-date")))
    (test-eq "false is present, not missing" 'boolean (property-kind (lookup fields "archived")))
    (test-equal "flow fields respect quotes/comments" '("design" "road,map" "a]b" "引用")
      (map property-value (property-value (lookup fields "tags"))))
    (test-equal "block list works with quoted hash" "Kim, Lin #1" (property-display (lookup fields "owners")))
    (test-equal "empty flow list stays a list" '() (property-value (lookup fields "empty")))
    (test-eq "blank value is null" 'null (property-kind (lookup fields "none")))
    (test-equal "hash inside a bare URL stays text" "https://example.net/#agenda" (property-display (lookup fields "url")))
    (test-equal "bare apostrophe is not syntax" "Today's notes" (property-display (lookup fields "summary")))))
(let-values (((fields partial?) (properties-read "---\nstatus: a\nstatus: b\nmap:\n  type: x\ncall: !tag raw\nvalid: true\n---\n")))
  (test-assert "duplicate and unsupported fields surface incomplete coverage" partial?)
  (test-equal "do not guess values from duplicate, nested mapping or tags" '("valid") (map car fields)))
(let-values (((fields partial?) (properties-read "---\nmixed:\n  - one\n    - nested\nvalid:\n- flat\n---\n")))
  (test-assert "unsupported indentation cannot flatten a nested list" (and partial? (not (assoc "mixed" fields))))
  (test-equal "compatible indentationless lists are supported" "flat" (property-display (lookup fields "valid"))))
(let-values (((fields partial?) (properties-read "---\nThis may be a Markdown thematic break\n")))
  (test-equal "unclosed delimiter is not an envelope" '() fields)
  (test-assert "normal Markdown is not an index failure" (not partial?)))
(let-values (((fields partial?) (properties-read
                  (string-append "---\nfield: " (make-string (* 65 1024) #\a) "\n---\n"))))
  (test-assert "oversized header leaves a visible gap" (and partial? (null? fields))))
(let* ((body "...\r\n正文\r\n")
       (lead (string-append (string (integer->char #xfeff)) "---\r\n# header\r\n"))
       (fields (string-append "active: FALSE   # no\r\ntitle: 'Old' # name\r\ncount: 2 # count\r\n"
                              "date: 2026-12-27\r\ntags: [paper, \"a]b\"] # list\r\n"
                              "people:\r\n  - 'Mei'  # preserve quote\r\n  # middle\r\n  - Jo  # second\r\n"
                              "unsafe: &anchor text\r\nduplicate: a\r\nduplicate: b\r\n"))
       (source (string-append lead fields body))
       (changed (edit source "people" "[Mei, Kai]")))
  (test-equal "block edits leave unchanged items, comments, BOM, EOL and body intact"
    (string-append lead "active: FALSE   # no\r\ntitle: 'Old' # name\r\ncount: 2 # count\r\n"
     "date: 2026-12-27\r\ntags: [paper, \"a]b\"] # list\r\n"
     "people:\r\n  - 'Mei'  # preserve quote\r\n  # middle\r\n  - \"Kai\"  # second\r\n"
     "unsafe: &anchor text\r\nduplicate: a\r\nduplicate: b\r\n" body) changed)
  (test-equal "typing false into a text field does not convert it to boolean"
    "---\ntitle: \"false\" # name\n---\n" (edit "---\ntitle: 'Old' # name\n---\n" "title" "false"))
  (test-equal "boolean updates only its original token"
    "---\nactive: true   # no\n---" (edit "---\nactive: FALSE   # no\n---" "active" "true"))
  (test-equal "date validation retains dates"
    "---\ndate: 2028-02-29\n---" (edit "---\ndate: 2026-12-27\n---" "date" "2028-02-29"))
  (test-equal "flow lists can change size and preserve their trailing comment"
    "---\ntags: [\"paper\", 3, false] # ahead ]\n---\n"
    (edit "---\ntags: [\"a]b\"] # ahead ]\n---\n" "tags" "[paper, 3, false]"))
  (test-eq "identical typed values don't normalize formatting" 'unchanged (edit source "active" "false"))
  (for-each
    (lambda (item) (test-assert (car item) (not (edit source (car item) (cdr item)))))
    '(("active" . "perhaps") ("count" . "true") ("date" . "2027-02-29") ("unsafe" . "new")
      ("duplicate" . "c") ("people" . "[Mei]") ("tags" . "[[nested]]"))))
(test-end "Vault properties")
(finish-tests "Vault properties")
