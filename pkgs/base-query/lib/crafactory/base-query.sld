(define-library (crafactory base-query)
  (export make-base-row base-row-path base-row-fields base-cell base-columns base-query
          base-definition-read base-definition-view-name base-definition-view-columns
          base-definition-view-limit)
  (import (scheme base) (scheme char) (crafactory properties)
          (only (npl list) filter)
          (only (npl sort) list-sort)
          (only (npl string) string-contains-ci string-index string-prefix? string-trim-both)
          (only (npl hashtable) make-hash-table hash-table-ref/default hash-table-set!))
  (include "base-query.scm" "base-definition.scm"))
