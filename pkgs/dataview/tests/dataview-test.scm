(import (scheme base) (npl test) (crafactory properties) (crafactory base-query) (crafactory dataview))

(define (row path text)
  (let-values (((fields partial?) (properties-read (string-append "---\n" text "\n---\n"))))
    (make-base-row path fields)))
(define rows
  (list (row "Projects/Archive/old.md" "rank: 10\ndue: 2027-03-07\nstate: open\nready: true\ntags: [field/植物, \"#private\"]")
        (row "Projects/a.md" "rank: 2\ndue: 2027-01-08\nstate: open\nready: true\ntags: Field")
        (row "Projects/b.md" "rank: '2'\nstate: open\ntags: [fields, 42]")
        (row "Projects/c.md" "rank: 20\nstate: 'with a \"quote\"'\nready: null")
        (row "Projects/d.md" "state: draft")
        (row "Projects-old/y.md" "rank: 99\nstate: open")
        (row "z.md" "rank: 999\nstate: open")))
(define (parsed text)
  (let-values (((query problem) (dataview-parse text)))
    (if query query (error problem))))
(define (run text)
  (let-values (((hits total) (dataview-run (parsed text) rows)))
    (cons total (map base-row-path hits))))
(define (message text)
  (let-values (((query problem) (dataview-parse text))) (and (not query) problem)))

(test-begin "Dataview")
(test-equal "TABLE projects only explicit columns" '("rank" "state") (dataview-columns (parsed "table rank, state")))
(test-equal "LIST has no property columns" '() (dataview-columns (parsed "\n list\r\n")))
(test-equal "folder segments, typed AND predicates, descending sort and post-sort limit"
            '(2 "Projects/Archive/old.md")
            (run "TABLE rank, state\nFROM \"Projects\"\nWHERE rank > 1\nWHERE state = \"open\"\nSORT rank DESC\nLIMIT 1"))
(test-equal "no implicit numeric coercion" '(1 "Projects/b.md")
            (run "LIST\nFROM \"Projects\"\nWHERE rank=\"2\""))
(test-equal "date and boolean comparisons" '(1 "Projects/Archive/old.md")
            (run "LIST\nWHERE due > 2027-02-01\nWHERE ready = true"))
(test-equal "null is distinct from missing" '(1 "Projects/c.md")
            (run "LIST\nWHERE ready = null"))
(test-equal "escaped text" '(1 "Projects/c.md")
            (run "LIST\nWHERE state = \"with a \\\"quote\\\"\""))
(test-equal "no matches is a successful query" '(0) (run "LIST\nFROM \"Unknown\""))
(test-equal "case-folded tag source includes nested segments, respects typed WHERE and post-sort LIMIT"
            '(2 "Projects/Archive/old.md")
            (run "TABLE rank\nFROM #FIELD\nWHERE ready = true\nSORT rank DESC\nLIMIT 1"))
(test-equal "Unicode nested tag source and quoted YAML marker"
            '(1 "Projects/Archive/old.md") (run "LIST\nFROM #field/植物"))
(test-equal "quoted property may include a leading hash"
            '(1 "Projects/Archive/old.md") (run "LIST\nFROM #private"))
(test-equal "tag source does not match arbitrary tag prefixes"
            '(0) (run "LIST\nFROM #fie"))
(test-equal "combine a nested folder and case-folded YAML tag"
            '(1 "Projects/Archive/old.md") (run "LIST\nFROM #FIELD AND \"Projects/Archive\""))
(test-equal "AND binds tighter than OR; duplicate match is returned once"
            '(2 "Projects/Archive/old.md" "Projects/a.md")
            (run "LIST\nFROM #field OR \"Projects/Archive\" AND #private\nSORT rank DESC"))
(test-equal "mixed sources retain WHERE, sort and limit semantics"
            '(2 "Projects-old/y.md")
            (run "TABLE rank\nFROM #field AND \"Projects/Archive\" OR \"Projects-old\"\nWHERE rank > 5\nSORT rank DESC\nLIMIT 1"))
(test-equal "path sort override" '(7 "z.md") (run "LIST\nSORT file.path DESC\nLIMIT 1"))
(test-equal "diagnostic preserves the source line" "Line 3: LIMIT must be an integer from 1 to 100"
            (message "LIST\n\nLIMIT 101"))
(test-group "Reject unsupported input without a fallback query"
  (for-each (lambda (source) (test-assert source (string? (message source))))
            (list "" "TASK" "LIST x" "TABLE" "TABLE rank rank" "TABLE rank, rank"
                  "TABLE a,b,c,d,e" "TABLE rank AS Score" "LIST\nFROM Projects"
                  "LIST\nFROM \"../Projects\"" "LIST\nFROM \"/Projects\""
                  "LIST\nFROM \"Projects//Archive\"" "LIST\nFROM \"Projects/\""
                  "LIST\nFROM #field/" "LIST\nFROM #field//notes" "LIST\nFROM #123"
                  "LIST\nFROM #field AND" "LIST\nFROM OR #field" "LIST\nFROM #field #private"
                  "LIST\nFROM #field AND OR #private" "LIST\nFROM #field OR \"../Projects\""
                  (let loop ((n 16) (s "LIST\nFROM #field"))
                    (if (= n 0) s (loop (- n 1) (string-append s " OR #field"))))
                  "LIST\nWHERE state = #field"
                  "LIST\nWHERE rank >= 2" "LIST\nWHERE state = open" "LIST\nWHERE state = \"open"
                  "LIST\nWHERE state = \"\\q\"" "LIST\nWHERE rank = (read)"
                  "LIST\nWHERE ready < true" "LIST\nWHERE rank = 1 OR rank = 2"
                  "LIST\nSORT rank\nFROM \"Projects\"" "LIST\nLIMIT 1\nLIMIT 2"
                  "LIST\nLIMIT -1" "LIST\nLIMIT 1e1" (make-string 4097 #\x))))
(test-end "Dataview")
(finish-tests "Dataview")
