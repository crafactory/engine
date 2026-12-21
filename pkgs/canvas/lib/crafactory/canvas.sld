(define-library (crafactory canvas)
  (export canvas-parse canvas-nodes canvas-edges canvas-node-id canvas-node-kind
          canvas-node-label canvas-node-value canvas-project canvas-hit canvas-draw)
  (import (scheme base) (scheme inexact) (npl json) (crafactory draw2d)
          (only (npl hashtable) make-hash-table hash-table-ref/default hash-table-set!)
          (only (npl list) filter))
  (include "canvas.scm"))
