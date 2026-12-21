(import (scheme base) (npl test) (crafactory document))
(test-begin "Document model")
(let* ((body (string-append "---\r\ntags: [[Metadata]]\r\n...\r\n# Main\n\n"
                            "## A\n\nSee **[[Note|Alias]]** and `[[Code]]`, ![[Image.png]].\n\n"
                            "### Subsection\n\n## B\n\n[[Tail]]\n"))
       (blocks (document-parse 'fixture (string->utf8 body)))
       (headings (markdown-headings blocks)))
  (test-equal "leading YAML omitted" "Main" (document-title blocks #f))
  (test-equal "ordered wiki links ignore metadata, code and embeds" '("Note" "Tail")
              (document-wiki-targets blocks))
  (test-equal "heading hierarchy" '(1 2 3 2) (map (lambda (h) (vector-ref h 1)) headings))
  (test-equal "section keeps the subordinate heading without the next peer"
              '("A" "Subsection")
              (map (lambda (h) (vector-ref h 2)) (markdown-headings (article-section blocks (cadr headings)))))
  (test-equal "unclosed header stays in body" "---\n# Raw" (note-markdown-body "---\n# Raw")))
(test-end "Document model")
(finish-tests "Document model")
