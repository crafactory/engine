(define-library (crafactory store)
  (export store-open store-root store-paths store-member? store-read/limit)
  (import (scheme base) (scheme file)
          (only (npl fs) fs-realpath fs-lstat fs-stat-type fs-stat-size
                fs-list-directory path-join)
          (only (npl sort) list-sort)
          (only (npl string) string-index)
          (only (npl hashtable) make-hash-table hash-table-ref/default hash-table-set!))
  (include "store.scm"))
