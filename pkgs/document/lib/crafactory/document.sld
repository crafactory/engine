(define-library (crafactory document)
  (export document-parse document-wiki-targets note-markdown-body
          markdown-headings document-title article-section markdown-attr markdown-prose
          document-live-tables document-table-cell-literal document-table-structure-plan)
  (import (scheme base) (mynpl markdown) (only (crafactory properties) split-frontmatter)
          (only (npl string) string-join string-index) (only (npl list) drop))
  (include "document.scm" "table-edit.scm"))
