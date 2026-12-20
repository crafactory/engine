(define-library (engine widgets)
  (export engine-palette tone txt caps line divider fill-space identified
          compact pill scroll-area row-fragment)
  (import (scheme base) (npl ui)
          (only (npl ui draw) draw-quad!)
          (only (npl ui scene) node-prop-set! node-rect-h node-scroll-y node-scroll-set!))
  (include "widgets.scm"))
