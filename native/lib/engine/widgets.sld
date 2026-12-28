(define-library (engine widgets)
  (export engine-palette tone txt caps line divider fill-space identified
          compact pill scroll-area row-fragment workspace-dialog rail-glyph engine-mark)
  (import (scheme base) (npl ui)
          (only (npl ui draw) draw-quad!)
          (npl ui path)
          (only (npl ui native) KEY-ESCAPE)
          (only (npl ui scene) node-prop-set! node-rect-h node-scroll-y node-scroll-set!))
  (include "widgets.scm"))
