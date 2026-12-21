(define-library (crafactory document)
  (export document-parse document-wiki-targets note-markdown-body
          markdown-headings document-title article-section markdown-attr markdown-prose)
  (import (scheme base) (mynpl markdown)
          (only (npl string) string-index string-join) (only (npl list) take drop))
  (include "document.scm"))
