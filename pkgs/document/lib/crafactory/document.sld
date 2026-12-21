(define-library (crafactory document)
  (export document-parse document-wiki-targets note-markdown-body
          markdown-headings document-title article-section markdown-attr markdown-prose)
  (import (scheme base) (mynpl markdown) (only (crafactory properties) split-frontmatter)
          (only (npl string) string-join) (only (npl list) drop))
  (include "document.scm"))
