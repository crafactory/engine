(define-library (crafactory graph)
  (export graph-empty graph-add-source! graph-neighbors graph-source-indexed? graph-shortest-path
          graph-coverage graph-mark-partial! graph-partial?)
  (import (scheme base)
          (only (npl sort) list-sort)
          (only (npl hashtable) make-hash-table hash-table-ref/default hash-table-set!))
  (include "graph.scm"))
