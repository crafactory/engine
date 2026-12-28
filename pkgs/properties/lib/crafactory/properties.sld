(define-library (crafactory properties)
  (export split-frontmatter properties-read property-read-scalar property-kind property-value property-display
          property-editor-value property-edit-plan property-tags property-tag-edit-plan)
  (import (scheme base) (scheme char) (scheme inexact) (npl json)
          (only (npl list) filter)
          (only (npl string) string-index string-join string-trim-both string-contains)
          (only (npl hashtable) make-hash-table hash-table-ref/default hash-table-set!))
  (include "properties.scm"))
